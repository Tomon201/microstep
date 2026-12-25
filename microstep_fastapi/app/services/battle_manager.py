import asyncio
from contextlib import contextmanager, suppress
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
import math
import random
import time
from typing import Any, Generator

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from sqlalchemy import delete, select
from sqlalchemy.orm import Session, joinedload

from app.core.database import SessionLocal, get_db
from app.core.deps import get_user_from_access_token
from app.models.battle import (
    Battlefield,
    BattleRoom,
    BattleRoomParticipant,
)
from app.models.user import utcnow

ROOM_TTL_MINUTES = 40
IN_PROGRESS_GRACE_MINUTES = 15
ACTIVE_MATCH_PHASES = frozenset({"countdown", "round_question", "round_result", "picking_next"})
BASE_CORRECT_POINTS = 100
MAX_SPEED_BONUS_POINTS = 50
MIN_PLAYERS_TO_START = 2
MIN_QUESTIONS_TO_START = 3
WS_CLOSE_UNAUTHORIZED = 4401


def as_utc(dt: datetime) -> datetime:
    if dt.tzinfo is None:
        return dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def is_room_expired(status: str, expires_at: datetime, now: datetime | None = None) -> bool:
    now_utc = as_utc(now or utcnow())
    exp_utc = as_utc(expires_at)
    if status == "in_progress":
        return now_utc >= (exp_utc + timedelta(minutes=IN_PROGRESS_GRACE_MINUTES))
    return now_utc >= exp_utc


@contextmanager
def open_db_session(app: FastAPI | None = None) -> Generator[Session, None, None]:
    if app is not None and get_db in app.dependency_overrides:
        override = app.dependency_overrides[get_db]
        gen = override()
        db = next(gen)
        try:
            yield db
        finally:
            with suppress(StopIteration):
                next(gen)
    else:
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()


@dataclass(frozen=True)
class QuestionSnapshot:
    question_id: str
    text: str
    options: tuple[str, ...]
    correct_index: int
    picker_label: str | None
    difficulty: str


@dataclass
class PlayerAnswer:
    answer_index: int
    elapsed_ms: int
    order: int


@dataclass
class RuntimeParticipant:
    player_id: str
    display_name: str
    joined_at: datetime
    websocket: WebSocket | None = None
    total_score: int = 0
    correct_count: int = 0
    total_time_ms: int = 0


@dataclass
class RuntimeBattleRoom:
    room_id: str
    room_code: str
    battlefield_id: str
    battlefield_title: str
    battlefield_description: str
    host_id: str
    is_public: bool
    max_players: int
    answer_time_sec: int
    pick_time_sec: int
    scoring_mode: str
    max_questions: int | None
    created_at: datetime
    expires_at: datetime

    phase: str = "lobby"
    participants: dict[str, RuntimeParticipant] = field(default_factory=dict)

    source_questions: list[QuestionSnapshot] = field(default_factory=list)
    remaining_questions: list[tuple[int, QuestionSnapshot]] = field(default_factory=list)
    current_question: QuestionSnapshot | None = None
    current_round: int = 0
    total_rounds: int = 0
    round_started_mono: float = 0.0
    current_answers: dict[str, PlayerAnswer] = field(default_factory=dict)
    all_answered_event: asyncio.Event | None = None

    current_picker_id: str | None = None
    offered_candidate_ids: set[str] = field(default_factory=set)
    picked_question_id: str | None = None
    question_picked_event: asyncio.Event | None = None
    match_task: asyncio.Task[None] | None = None

    _lock: asyncio.Lock | None = field(default=None, repr=False, compare=False)
    _lock_loop: asyncio.AbstractEventLoop | None = field(default=None, repr=False, compare=False)

    @property
    def lock(self) -> asyncio.Lock:
        loop = asyncio.get_running_loop()
        if self._lock is None or self._lock_loop is not loop:
            self._lock = asyncio.Lock()
            self._lock_loop = loop
        return self._lock

    @property
    def db_status(self) -> str:
        if self.phase in ACTIVE_MATCH_PHASES:
            return "in_progress"
        if self.phase == "finished":
            return "finished"
        return "lobby"

    def build_lobby_payload(self) -> dict[str, Any]:
        return {
            "type": "lobby_state",
            "room_code": self.room_code,
            "battlefield_id": self.battlefield_id,
            "battlefield_title": self.battlefield_title,
            "battlefield_description": self.battlefield_description,
            "host_id": self.host_id,
            "is_public": self.is_public,
            "max_players": self.max_players,
            "answer_time_sec": self.answer_time_sec,
            "pick_time_sec": self.pick_time_sec,
            "scoring_mode": self.scoring_mode,
            "expires_at": as_utc(self.expires_at).isoformat(),
            "can_start": len(self.participants) >= MIN_PLAYERS_TO_START,
            "participants": [
                {
                    "player_id": p.player_id,
                    "display_name": p.display_name,
                    "joined_at": as_utc(p.joined_at).isoformat(),
                    "is_host": p.player_id == self.host_id,
                }
                for p in self.participants.values()
            ],
        }

    def build_finished_state_payload(
        self,
        *,
        left_player_id: str,
        left_display_name: str,
    ) -> dict[str, Any]:
        can_rematch = (utcnow() < as_utc(self.expires_at)) and (
            len(self.participants) >= MIN_PLAYERS_TO_START
        )
        return {
            "type": "finished_state",
            "room_code": self.room_code,
            "host_id": self.host_id,
            "can_rematch": can_rematch,
            "expires_at": as_utc(self.expires_at).isoformat(),
            "left_player_id": left_player_id,
            "left_display_name": left_display_name,
            "participants": [
                {
                    "player_id": p.player_id,
                    "display_name": p.display_name,
                    "joined_at": as_utc(p.joined_at).isoformat(),
                    "is_host": p.player_id == self.host_id,
                }
                for p in self.participants.values()
            ],
        }

    def build_leaderboard(self) -> list[dict[str, Any]]:
        ordered = sorted(
            self.participants.values(),
            key=lambda p: (-p.total_score, -p.correct_count, p.total_time_ms, as_utc(p.joined_at)),
        )
        return [
            {
                "rank": idx,
                "player_id": p.player_id,
                "display_name": p.display_name,
                "score": p.total_score,
                "correct_count": p.correct_count,
                "total_time_ms": p.total_time_ms,
                "is_host": p.player_id == self.host_id,
            }
            for idx, p in enumerate(ordered, start=1)
        ]


def _make_runtime_room_from_db(room_row: BattleRoom) -> RuntimeBattleRoom:
    bf = room_row.battlefield
    return RuntimeBattleRoom(
        room_id=room_row.id,
        room_code=room_row.room_code,
        battlefield_id=bf.id,
        battlefield_title=bf.title,
        battlefield_description=bf.description,
        host_id=room_row.host_id,
        is_public=room_row.is_public,
        max_players=room_row.max_players,
        answer_time_sec=bf.answer_time_sec,
        pick_time_sec=bf.pick_time_sec,
        scoring_mode=bf.scoring_mode,
        max_questions=bf.max_questions,
        created_at=as_utc(room_row.created_at),
        expires_at=as_utc(room_row.expires_at),
        phase=room_row.status if room_row.status in {"lobby", "finished"} else "lobby",
    )


async def _safe_send_json(ws: WebSocket | None, payload: dict[str, Any]) -> None:
    if ws is None:
        return
    with suppress(Exception):
        await ws.send_json(payload)


async def _safe_close_ws(ws: WebSocket | None, code: int = 1000) -> None:
    if ws is None:
        return
    with suppress(Exception):
        await ws.close(code=code)


async def _send_batch(targets: list[tuple[WebSocket | None, dict[str, Any]]]) -> None:
    for ws, payload in targets:
        await _safe_send_json(ws, payload)


async def _close_batch(sockets: list[WebSocket | None], code: int = 1000) -> None:
    for ws in sockets:
        await _safe_close_ws(ws, code=code)


def _extract_int_field(msg: dict[str, Any], key: str) -> Any:
    if key in msg:
        return msg[key]
    nested = msg.get("payload")
    if isinstance(nested, dict) and key in nested:
        return nested[key]
    return None


def _extract_str_field(msg: dict[str, Any], key: str) -> str | None:
    val = msg.get(key)
    if val is None and isinstance(msg.get("payload"), dict):
        val = msg["payload"].get(key)
    if isinstance(val, str) and val.strip():
        return val.strip()
    return None


class BattleManager:
    def __init__(self) -> None:
        self.rooms: dict[str, RuntimeBattleRoom] = {}
        self.countdown_sec: float = 3.0
        self.round_result_pause_sec: float = 3.0
        self.cleanup_interval_sec: float = 300.0
        self._cleanup_task: asyncio.Task[None] | None = None
        self._app: FastAPI | None = None

    async def on_startup(self, app: FastAPI | None = None) -> None:
        self._app = app
        # Purge all ephemeral battle rooms left over from previous process runs;
        # in-memory WebSocket connections are lost on restart. Battlefields stay intact.
        with open_db_session(app) as db:
            db.execute(delete(BattleRoomParticipant))
            db.execute(delete(BattleRoom))
            db.commit()
        self.rooms.clear()
        if self._cleanup_task is None or self._cleanup_task.done():
            self._cleanup_task = asyncio.create_task(self._periodic_cleanup_loop())

    async def on_shutdown(self) -> None:
        if self._cleanup_task is not None and not self._cleanup_task.done():
            self._cleanup_task.cancel()
            with suppress(asyncio.CancelledError):
                await self._cleanup_task
        self._cleanup_task = None

        rooms_snapshot = list(self.rooms.values())
        self.rooms.clear()
        for room in rooms_snapshot:
            if room.match_task is not None and not room.match_task.done():
                room.match_task.cancel()
                with suppress(asyncio.CancelledError):
                    await room.match_task
            sockets = [p.websocket for p in room.participants.values()]
            await _close_batch(sockets, code=1001)

    async def _periodic_cleanup_loop(self) -> None:
        try:
            while True:
                await asyncio.sleep(self.cleanup_interval_sec)
                with suppress(Exception):
                    with open_db_session(self._app) as db:
                        await self.cleanup_expired_rooms(db)
        except asyncio.CancelledError:
            raise

    def register_room(self, room_row: BattleRoom) -> RuntimeBattleRoom:
        runtime = _make_runtime_room_from_db(room_row)
        self.rooms[room_row.room_code] = runtime
        return runtime

    async def evict_room(
        self,
        room_code: str,
        *,
        error_code: str | None = None,
        close_code: int = 4002,
        only_if_expired: bool = False,
        db_expires_at: datetime | None = None,
    ) -> bool:
        room = self.rooms.get(room_code)
        if room is None:
            return False

        current_task = asyncio.current_task()
        async with room.lock:
            if self.rooms.get(room_code) is not room or room.phase in {"cancelled", "closed"}:
                return False
            if db_expires_at is not None:
                room.expires_at = as_utc(db_expires_at)
            if only_if_expired and not is_room_expired(room.db_status, room.expires_at):
                return False

            self.rooms.pop(room_code, None)
            task = room.match_task
            room.match_task = None
            if task is not None and task is not current_task and not task.done():
                task.cancel()

            sockets = [p.websocket for p in room.participants.values()]
            room.participants.clear()
            room.phase = "cancelled"

        if task is not None and task is not current_task:
            with suppress(asyncio.CancelledError):
                await task

        if error_code:
            targets = [(ws, {"type": "error", "code": error_code}) for ws in sockets]
            await _send_batch(targets)
        await _close_batch(sockets, code=close_code)
        return True

    async def cleanup_rooms_for_battlefield(self, battlefield_id: str) -> None:
        matching_codes = [
            code for code, room in list(self.rooms.items()) if room.battlefield_id == battlefield_id
        ]
        for code in matching_codes:
            await self.evict_room(code, error_code="error_room_not_found", close_code=4004)

    async def cleanup_expired_rooms(self, db: Session) -> int:
        now = as_utc(utcnow())
        candidates = list(
            db.scalars(
                select(BattleRoom)
                .where(BattleRoom.expires_at <= now)
                .execution_options(populate_existing=True)
            )
        )
        expired_codes: set[str] = set()
        expired_db_ids: list[str] = []

        for room_row in candidates:
            if self.rooms.get(room_row.room_code) is not None:
                evicted = await self.evict_room(
                    room_row.room_code,
                    error_code="error_room_expired",
                    close_code=4002,
                    only_if_expired=True,
                    db_expires_at=room_row.expires_at,
                )
                if evicted:
                    expired_codes.add(room_row.room_code)
                    expired_db_ids.append(room_row.id)
            elif is_room_expired(room_row.status, room_row.expires_at, now):
                expired_codes.add(room_row.room_code)
                expired_db_ids.append(room_row.id)

        for code, runtime in list(self.rooms.items()):
            if code in expired_codes:
                continue
            if is_room_expired(runtime.db_status, runtime.expires_at, now):
                db_row = db.scalar(
                    select(BattleRoom)
                    .where(BattleRoom.room_code == code)
                    .execution_options(populate_existing=True)
                )
                if db_row is not None:
                    evicted = await self.evict_room(
                        code,
                        error_code="error_room_expired",
                        close_code=4002,
                        only_if_expired=True,
                        db_expires_at=db_row.expires_at,
                    )
                    if evicted:
                        expired_codes.add(code)
                        expired_db_ids.append(db_row.id)
                else:
                    evicted = await self.evict_room(
                        code,
                        error_code="error_room_expired",
                        close_code=4002,
                        only_if_expired=True,
                    )
                    if evicted:
                        expired_codes.add(code)

        if expired_db_ids:
            db.execute(delete(BattleRoom).where(BattleRoom.id.in_(expired_db_ids)))
            db.commit()

        return len(expired_codes)

    async def check_and_expire_single_room(self, db: Session, room_row: BattleRoom) -> bool:
        if self.rooms.get(room_row.room_code) is not None:
            evicted = await self.evict_room(
                room_row.room_code,
                error_code="error_room_expired",
                close_code=4002,
                only_if_expired=True,
                db_expires_at=room_row.expires_at,
            )
            if not evicted:
                return False
        elif not is_room_expired(room_row.status, room_row.expires_at):
            return False

        db.execute(delete(BattleRoom).where(BattleRoom.id == room_row.id))
        db.commit()
        return True

    def get_active_participant_count(self, room_code: str, db_fallback_count: int = 0) -> int:
        runtime = self.rooms.get(room_code)
        if runtime is not None:
            return len(runtime.participants)
        return db_fallback_count

    async def _delete_room_in_db(self, app: FastAPI | None, room_id: str) -> None:
        with open_db_session(app) as db:
            db_room = db.get(BattleRoom, room_id)
            if db_room is not None:
                db.delete(db_room)
                db.commit()

    async def _set_room_status_in_db(self, app: FastAPI | None, room_id: str, new_status: str) -> None:
        with open_db_session(app) as db:
            db_room = db.get(BattleRoom, room_id)
            if db_room is not None:
                db_room.status = new_status
                db.commit()

    async def _handle_player_exit(
        self,
        room: RuntimeBattleRoom,
        player_id: str,
        app: FastAPI | None,
        *,
        expected_ws: WebSocket | None = None,
    ) -> None:
        send_targets: list[tuple[WebSocket | None, dict[str, Any]]] = []
        close_targets: list[WebSocket | None] = []
        cancel_task: asyncio.Task[None] | None = None
        should_delete_room_db = False
        should_remove_participant_db = False
        new_host_id_for_db: str | None = None

        async with room.lock:
            participant = room.participants.get(player_id)
            if participant is None:
                return
            if expected_ws is not None and participant.websocket is not expected_ws:
                # A newer connection superseded this socket; do not treat as exit
                return
            if room.phase in {"closed", "cancelled"}:
                room.participants.pop(player_id, None)
                return

            if room.phase in ACTIVE_MATCH_PHASES:
                left_name = participant.display_name
                room.phase = "cancelled"
                cancel_task = room.match_task
                room.match_task = None
                remaining_sockets = [
                    p.websocket for pid, p in room.participants.items() if pid != player_id
                ]
                room.participants.clear()
                if self.rooms.get(room.room_code) is room:
                    self.rooms.pop(room.room_code, None)
                should_delete_room_db = True

                cancel_payload = {
                    "type": "match_cancelled",
                    "reason": "match_cancelled_player_left",
                    "left_player_id": player_id,
                    "left_display_name": left_name,
                }
                send_targets = [(ws, cancel_payload) for ws in remaining_sockets]
                close_targets = remaining_sockets
            elif room.phase == "lobby":
                room.participants.pop(player_id, None)
                should_remove_participant_db = True
                if len(room.participants) == 0:
                    room.phase = "closed"
                    if self.rooms.get(room.room_code) is room:
                        self.rooms.pop(room.room_code, None)
                    should_delete_room_db = True
                else:
                    if room.host_id == player_id or room.host_id not in room.participants:
                        room.host_id = next(iter(room.participants.keys()))
                        new_host_id_for_db = room.host_id
                    lobby_payload = room.build_lobby_payload()
                    send_targets = [(p.websocket, lobby_payload) for p in room.participants.values()]
            elif room.phase == "finished":
                left_name = participant.display_name
                room.participants.pop(player_id, None)
                should_remove_participant_db = True
                if len(room.participants) == 0:
                    room.phase = "closed"
                    if self.rooms.get(room.room_code) is room:
                        self.rooms.pop(room.room_code, None)
                    should_delete_room_db = True
                else:
                    if room.host_id == player_id or room.host_id not in room.participants:
                        room.host_id = next(iter(room.participants.keys()))
                        new_host_id_for_db = room.host_id
                    finished_state = room.build_finished_state_payload(
                        left_player_id=player_id,
                        left_display_name=left_name,
                    )
                    send_targets = [(p.websocket, finished_state) for p in room.participants.values()]

        if should_delete_room_db:
            await self._delete_room_in_db(app, room.room_id)

        if cancel_task is not None and not cancel_task.done():
            cancel_task.cancel()
            with suppress(asyncio.CancelledError):
                await cancel_task

        if not should_delete_room_db and (should_remove_participant_db or new_host_id_for_db is not None):
            still_absent = should_remove_participant_db and (player_id not in room.participants)
            current_host_for_db = (
                room.host_id
                if new_host_id_for_db is not None
                and room.phase not in {"closed", "cancelled"}
                and bool(room.participants)
                else None
            )
            if still_absent or current_host_for_db is not None:
                with open_db_session(app) as db:
                    if still_absent:
                        db.execute(
                            delete(BattleRoomParticipant).where(
                                BattleRoomParticipant.room_id == room.room_id,
                                BattleRoomParticipant.player_id == player_id,
                            )
                        )
                    if current_host_for_db is not None:
                        db_room = db.get(BattleRoom, room.room_id)
                        if db_room is not None:
                            db_room.host_id = current_host_for_db
                    db.commit()

        await _send_batch(send_targets)
        await _close_batch(close_targets, code=1000)

    async def _run_match(self, room: RuntimeBattleRoom, app: FastAPI | None) -> None:
        try:
            async with room.lock:
                shuffled = list(room.source_questions)
                random.shuffle(shuffled)
                total_rounds = (
                    min(room.max_questions, len(shuffled))
                    if room.max_questions is not None
                    else len(shuffled)
                )
                room.remaining_questions = [(idx, q) for idx, q in enumerate(shuffled, start=1)]
                room.total_rounds = total_rounds
                room.current_round = 0
                room.phase = "countdown"
                countdown_payload = {
                    "type": "countdown",
                    "duration_sec": max(1, int(math.ceil(self.countdown_sec))),
                    "total_rounds": total_rounds,
                    "total_players": len(room.participants),
                    "scoring_mode": room.scoring_mode,
                    "answer_time_sec": room.answer_time_sec,
                    "pick_time_sec": room.pick_time_sec,
                }
                targets = [(p.websocket, countdown_payload) for p in room.participants.values()]

            await _send_batch(targets)
            await asyncio.sleep(self.countdown_sec)

            # Round 1: random question
            async with room.lock:
                if room.phase == "cancelled" or not room.remaining_questions:
                    return
                first_idx = random.randrange(len(room.remaining_questions))
                _, next_question = room.remaining_questions.pop(first_idx)
                picked_by_player_id: str | None = None
                was_auto_picked = True

            for round_num in range(1, total_rounds + 1):
                if is_room_expired("in_progress", room.expires_at):
                    evicted = await self.evict_room(
                        room.room_code,
                        error_code="error_room_expired",
                        close_code=4002,
                        only_if_expired=True,
                    )
                    if evicted:
                        await self._delete_room_in_db(app, room.room_id)
                    return

                async with room.lock:
                    if room.phase == "cancelled":
                        return
                    room.phase = "round_question"
                    room.current_round = round_num
                    room.current_question = next_question
                    room.current_answers = {}
                    room.current_picker_id = None
                    room.offered_candidate_ids = set()
                    room.picked_question_id = None
                    room.all_answered_event = asyncio.Event()
                    room.round_started_mono = time.monotonic()

                    q_event = {
                        "type": "round_question",
                        "round_number": round_num,
                        "total_rounds": total_rounds,
                        "total_players": len(room.participants),
                        "duration_sec": room.answer_time_sec,
                        "picked_by_player_id": picked_by_player_id,
                        "was_auto_picked": was_auto_picked,
                        "question": {
                            "question_id": next_question.question_id,
                            "text": next_question.text,
                            "options": list(next_question.options),
                            "difficulty": next_question.difficulty,
                        },
                    }
                    all_answered_ev = room.all_answered_event
                    targets = [(p.websocket, q_event) for p in room.participants.values()]

                await _send_batch(targets)

                with suppress(asyncio.TimeoutError):
                    await asyncio.wait_for(all_answered_ev.wait(), timeout=room.answer_time_sec)

                async with room.lock:
                    if room.phase == "cancelled" or room.current_question is None:
                        return
                    room.phase = "round_result"
                    active_q = room.current_question
                    correct_ids: list[str] = []
                    best_speed_tuple: tuple[int, int, str] | None = None
                    player_results: list[dict[str, Any]] = []
                    answer_window_ms = max(1.0, room.answer_time_sec * 1000.0)

                    for pid, participant in room.participants.items():
                        ans = room.current_answers.get(pid)
                        if ans is None:
                            participant.total_time_ms += int(answer_window_ms)
                            player_results.append(
                                {
                                    "player_id": pid,
                                    "display_name": participant.display_name,
                                    "answer_index": None,
                                    "is_correct": False,
                                    "elapsed_ms": None,
                                    "points_earned": 0,
                                    "total_score": participant.total_score,
                                }
                            )
                            continue

                        participant.total_time_ms += ans.elapsed_ms
                        is_correct = ans.answer_index == active_q.correct_index
                        points = 0
                        if is_correct:
                            correct_ids.append(pid)
                            participant.correct_count += 1
                            if room.scoring_mode == "speed_bonus":
                                ratio = max(0.0, min(1.0, 1.0 - (ans.elapsed_ms / answer_window_ms)))
                                points = BASE_CORRECT_POINTS + round(MAX_SPEED_BONUS_POINTS * ratio)
                                cand = (ans.elapsed_ms, ans.order, pid)
                                if best_speed_tuple is None or cand < best_speed_tuple:
                                    best_speed_tuple = cand
                            else:
                                points = BASE_CORRECT_POINTS
                            participant.total_score += points

                        player_results.append(
                            {
                                "player_id": pid,
                                "display_name": participant.display_name,
                                "answer_index": ans.answer_index,
                                "is_correct": is_correct,
                                "elapsed_ms": ans.elapsed_ms,
                                "points_earned": points,
                                "total_score": participant.total_score,
                            }
                        )

                    if correct_ids:
                        if room.scoring_mode == "speed_bonus" and best_speed_tuple is not None:
                            round_winner_id: str | None = best_speed_tuple[2]
                        else:
                            round_winner_id = random.choice(correct_ids)
                    else:
                        round_winner_id = None

                    has_next_round = round_num < total_rounds and bool(room.remaining_questions)
                    next_picker_id: str | None = None
                    if has_next_round and room.participants:
                        next_picker_id = (
                            round_winner_id
                            if round_winner_id is not None and round_winner_id in room.participants
                            else random.choice(list(room.participants.keys()))
                        )

                    result_payload = {
                        "type": "round_result",
                        "round_number": round_num,
                        "total_rounds": total_rounds,
                        "duration_sec": max(1, int(math.ceil(self.round_result_pause_sec))),
                        "question_id": active_q.question_id,
                        "correct_index": active_q.correct_index,
                        "scoring_mode": room.scoring_mode,
                        "round_winner_id": round_winner_id,
                        "next_picker_id": next_picker_id,
                        "player_results": player_results,
                        "leaderboard": room.build_leaderboard(),
                    }
                    targets = [(p.websocket, result_payload) for p in room.participants.values()]

                await _send_batch(targets)
                await asyncio.sleep(self.round_result_pause_sec)

                if not has_next_round:
                    break

                # Anti-spoiler closed card picking phase
                async with room.lock:
                    if room.phase == "cancelled" or not room.remaining_questions:
                        return
                    room.phase = "picking_next"
                    if next_picker_id not in room.participants:
                        next_picker_id = random.choice(list(room.participants.keys()))
                    picker_name = room.participants[next_picker_id].display_name

                    sample_size = min(3, len(room.remaining_questions))
                    sampled = random.sample(room.remaining_questions, k=sample_size)
                    closed_cards = [
                        {
                            "question_id": q.question_id,
                            "difficulty": q.difficulty,
                            "picker_label": q.picker_label,
                            "card_number": card_num,
                        }
                        for card_num, q in sampled
                    ]
                    room.current_picker_id = next_picker_id
                    room.offered_candidate_ids = {q.question_id for _, q in sampled}
                    room.picked_question_id = None
                    room.question_picked_event = asyncio.Event()
                    picked_ev = room.question_picked_event

                    targets = []
                    for pid, p in room.participants.items():
                        is_picker = pid == next_picker_id
                        targets.append(
                            (
                                p.websocket,
                                {
                                    "type": "picking_next",
                                    "next_round_number": round_num + 1,
                                    "total_rounds": total_rounds,
                                    "picker_id": next_picker_id,
                                    "picker_display_name": picker_name,
                                    "duration_sec": room.pick_time_sec,
                                    "is_picker": is_picker,
                                    "cards": closed_cards if is_picker else [],
                                },
                            )
                        )

                await _send_batch(targets)

                with suppress(asyncio.TimeoutError):
                    await asyncio.wait_for(picked_ev.wait(), timeout=room.pick_time_sec)

                async with room.lock:
                    if room.phase == "cancelled" or not room.remaining_questions:
                        return
                    chosen_id = room.picked_question_id
                    picked_by_player_id = next_picker_id
                    if chosen_id is not None:
                        match_idx = next(
                            (
                                i
                                for i, (_, q) in enumerate(room.remaining_questions)
                                if q.question_id == chosen_id
                            ),
                            None,
                        )
                    else:
                        match_idx = None

                    if match_idx is not None:
                        _, next_question = room.remaining_questions.pop(match_idx)
                        was_auto_picked = False
                    else:
                        rand_idx = random.randrange(len(room.remaining_questions))
                        _, next_question = room.remaining_questions.pop(rand_idx)
                        was_auto_picked = True

            # Match finished
            async with room.lock:
                if room.phase == "cancelled":
                    return
                room.phase = "finished"
                room.current_question = None
                room.current_picker_id = None
                room.offered_candidate_ids = set()
                room.match_task = None
                leaderboard = room.build_leaderboard()
                if leaderboard:
                    top_score = leaderboard[0]["score"]
                    winner_ids = [row["player_id"] for row in leaderboard if row["score"] == top_score]
                else:
                    winner_ids = []
                can_rematch = (utcnow() < as_utc(room.expires_at)) and (
                    len(room.participants) >= MIN_PLAYERS_TO_START
                )
                finished_payload = {
                    "type": "match_finished",
                    "total_rounds": total_rounds,
                    "scoring_mode": room.scoring_mode,
                    "winner_ids": winner_ids,
                    "leaderboard": leaderboard,
                    "can_rematch": can_rematch,
                    "expires_at": as_utc(room.expires_at).isoformat(),
                }
                targets = [(p.websocket, finished_payload) for p in room.participants.values()]

            await self._set_room_status_in_db(app, room.room_id, "finished")
            await _send_batch(targets)
        except asyncio.CancelledError:
            raise

    async def handle_websocket(
        self,
        websocket: WebSocket,
        *,
        room_code: str,
        token: str | None,
    ) -> None:
        await websocket.accept()
        app: FastAPI | None = websocket.scope.get("app")
        code = room_code.strip()

        if not token or not token.strip():
            await _safe_send_json(websocket, {"type": "error", "code": "error_unauthorized"})
            await _safe_close_ws(websocket, code=WS_CLOSE_UNAUTHORIZED)
            return

        # Short DB session #1: authenticate JWT and resolve authoritative User identity
        with open_db_session(app) as db:
            user = get_user_from_access_token(db, token)
            if user is not None:
                pid = user.id
                dname = (user.display_name or user.username or "Player").strip()[:100]
            else:
                pid = ""
                dname = ""

        if not pid:
            await _safe_send_json(websocket, {"type": "error", "code": "error_unauthorized"})
            await _safe_close_ws(websocket, code=WS_CLOSE_UNAUTHORIZED)
            return

        if not code:
            await _safe_send_json(websocket, {"type": "error", "code": "error_invalid_params"})
            await _safe_close_ws(websocket, code=4000)
            return

        # Short DB session #2: load room metadata without holding Session across await/lock
        room: RuntimeBattleRoom | None = None
        early_error: tuple[str, int] | None = None
        db_expires_at: datetime | None = None
        with open_db_session(app) as db:
            room_row = db.scalar(
                select(BattleRoom)
                .options(joinedload(BattleRoom.battlefield))
                .where(BattleRoom.room_code == code)
            )
            if room_row is None:
                early_error = ("error_room_not_found", 4004)
            else:
                db_expires_at = as_utc(room_row.expires_at)
                runtime = self.rooms.get(code)
                if runtime is None:
                    if is_room_expired(room_row.status, room_row.expires_at):
                        db.execute(delete(BattleRoom).where(BattleRoom.id == room_row.id))
                        db.commit()
                        early_error = ("error_room_expired", 4002)
                    elif room_row.status != "lobby":
                        early_error = ("error_match_started", 4003)
                    else:
                        room = self.register_room(room_row)
                else:
                    room = runtime

        if early_error is not None or room is None:
            err_code, close_code = early_error or ("error_room_not_found", 4004)
            await _safe_send_json(websocket, {"type": "error", "code": err_code})
            await _safe_close_ws(websocket, code=close_code)
            return

        join_error: tuple[str, int] | None = None
        should_evict_expired = False
        superseded_ws: WebSocket | None = None
        host_reassigned_id: str | None = None
        joined_at = utcnow()
        targets: list[tuple[WebSocket | None, dict[str, Any]]] = []

        async with room.lock:
            if self.rooms.get(code) is not room or room.phase in {"closed", "cancelled"}:
                join_error = ("error_room_not_found", 4004)
            else:
                if db_expires_at is not None:
                    room.expires_at = db_expires_at
                if is_room_expired(room.db_status, room.expires_at):
                    join_error = ("error_room_expired", 4002)
                    should_evict_expired = True
                elif room.phase != "lobby":
                    join_error = ("error_match_started", 4003)
                elif pid not in room.participants and len(room.participants) >= room.max_players:
                    join_error = ("error_room_full", 4005)
                else:
                    is_existing = pid in room.participants
                    if is_existing:
                        existing_p = room.participants[pid]
                        superseded_ws = existing_p.websocket
                        existing_p.display_name = dname
                        existing_p.websocket = websocket
                        joined_at = existing_p.joined_at
                    else:
                        joined_at = utcnow()
                        room.participants[pid] = RuntimeParticipant(
                            player_id=pid,
                            display_name=dname,
                            joined_at=joined_at,
                            websocket=websocket,
                        )

                    if room.host_id not in room.participants:
                        room.host_id = next(iter(room.participants.keys()))
                        host_reassigned_id = room.host_id

                    lobby_payload = room.build_lobby_payload()
                    targets = [(p.websocket, lobby_payload) for p in room.participants.values()]

        if join_error is not None:
            if should_evict_expired:
                evicted = await self.evict_room(
                    code,
                    error_code="error_room_expired",
                    close_code=4002,
                    only_if_expired=True,
                    db_expires_at=db_expires_at,
                )
                if evicted:
                    await self._delete_room_in_db(app, room.room_id)
            err_code, close_code = join_error
            await _safe_send_json(websocket, {"type": "error", "code": err_code})
            await _safe_close_ws(websocket, code=close_code)
            return

        # Short DB session #3: persist participant only if this socket is still active in RAM
        if (
            self.rooms.get(code) is room
            and room.phase not in {"closed", "cancelled"}
            and room.participants.get(pid) is not None
            and room.participants[pid].websocket is websocket
        ):
            with open_db_session(app) as db:
                db_room = db.get(BattleRoom, room.room_id)
                if db_room is not None:
                    existing_db_p = db.scalar(
                        select(BattleRoomParticipant).where(
                            BattleRoomParticipant.room_id == room.room_id,
                            BattleRoomParticipant.player_id == pid,
                        )
                    )
                    if existing_db_p is None:
                        db.add(
                            BattleRoomParticipant(
                                room_id=room.room_id,
                                player_id=pid,
                                display_name=dname,
                                joined_at=joined_at,
                            )
                        )
                    else:
                        existing_db_p.display_name = dname
                    if host_reassigned_id is not None and room.host_id == host_reassigned_id:
                        db_room.host_id = host_reassigned_id
                    db.commit()

        if superseded_ws is not None and superseded_ws is not websocket:
            await _safe_close_ws(superseded_ws, code=4009)
        await _send_batch(targets)

        try:
            while True:
                msg = await websocket.receive_json()
                if not isinstance(msg, dict):
                    await _safe_send_json(websocket, {"type": "error", "code": "error_invalid_command"})
                    continue

                cmd = msg.get("type") or msg.get("action") or msg.get("command")
                if cmd == "leave":
                    await self._handle_player_exit(room, pid, app, expected_ws=websocket)
                    await _safe_close_ws(websocket, code=1000)
                    return

                if cmd == "start_match":
                    await self._handle_start_match(room, pid, websocket, app)
                elif cmd == "submit_answer":
                    await self._handle_submit_answer(room, pid, websocket, msg)
                elif cmd == "pick_question":
                    await self._handle_pick_question(room, pid, websocket, msg)
                elif cmd == "rematch":
                    await self._handle_rematch(room, pid, websocket, app)
                else:
                    await _safe_send_json(websocket, {"type": "error", "code": "error_invalid_command"})
        except WebSocketDisconnect:
            await self._handle_player_exit(room, pid, app, expected_ws=websocket)
        except Exception:
            await self._handle_player_exit(room, pid, app, expected_ws=websocket)

    async def _handle_start_match(
        self,
        room: RuntimeBattleRoom,
        player_id: str,
        websocket: WebSocket,
        app: FastAPI | None,
    ) -> None:
        error_code: str | None = None
        should_evict_expired = False
        db_expires_at: datetime | None = None

        async with room.lock:
            if self.rooms.get(room.room_code) is not room or room.phase in {"closed", "cancelled"}:
                error_code = "error_room_not_found"
            elif is_room_expired(room.db_status, room.expires_at):
                should_evict_expired = True
            elif room.phase != "lobby":
                error_code = "error_match_started"
            elif player_id != room.host_id:
                error_code = "error_not_host"
            elif len(room.participants) < MIN_PLAYERS_TO_START:
                error_code = "error_not_enough_players"
            else:
                with open_db_session(app) as db:
                    db_room = db.get(BattleRoom, room.room_id)
                    if db_room is None:
                        error_code = "error_room_not_found"
                    else:
                        db_expires_at = as_utc(db_room.expires_at)
                        room.expires_at = db_expires_at
                        if is_room_expired(room.db_status, room.expires_at):
                            should_evict_expired = True
                        else:
                            bf = db.scalar(
                                select(Battlefield)
                                .options(joinedload(Battlefield.questions))
                                .where(Battlefield.id == room.battlefield_id)
                            )
                            if bf is None or len(bf.questions) < MIN_QUESTIONS_TO_START:
                                error_code = "error_not_enough_questions"
                            else:
                                room.battlefield_title = bf.title
                                room.battlefield_description = bf.description
                                room.answer_time_sec = bf.answer_time_sec
                                room.pick_time_sec = bf.pick_time_sec
                                room.scoring_mode = bf.scoring_mode
                                room.max_questions = bf.max_questions
                                room.source_questions = [
                                    QuestionSnapshot(
                                        question_id=q.id,
                                        text=q.text,
                                        options=tuple(q.options_json),
                                        correct_index=q.correct_index,
                                        picker_label=q.picker_label,
                                        difficulty=q.difficulty,
                                    )
                                    for q in bf.questions
                                ]
                                db_room.status = "in_progress"
                                db.commit()

                if error_code is None and not should_evict_expired:
                    for p in room.participants.values():
                        p.total_score = 0
                        p.correct_count = 0
                        p.total_time_ms = 0
                    room.phase = "countdown"
                    room.match_task = asyncio.create_task(self._run_match(room, app))

        if should_evict_expired:
            if await self.evict_room(
                room.room_code,
                error_code="error_room_expired",
                close_code=4002,
                only_if_expired=True,
                db_expires_at=db_expires_at,
            ):
                await self._delete_room_in_db(app, room.room_id)
            return
        if error_code is not None:
            await _safe_send_json(websocket, {"type": "error", "code": error_code})

    async def _handle_submit_answer(
        self,
        room: RuntimeBattleRoom,
        player_id: str,
        websocket: WebSocket,
        msg: dict[str, Any],
    ) -> None:
        raw_idx = _extract_int_field(msg, "answer_index")
        targets: list[tuple[WebSocket | None, dict[str, Any]]] = []
        error_code: str | None = None

        async with room.lock:
            if room.phase != "round_question" or room.current_question is None:
                error_code = "error_invalid_phase"
            elif player_id in room.current_answers:
                error_code = "error_already_answered"
            elif (
                not isinstance(raw_idx, int)
                or isinstance(raw_idx, bool)
                or not (0 <= raw_idx < len(room.current_question.options))
            ):
                error_code = "error_invalid_answer_index"
            else:
                elapsed_ms = int(
                    max(
                        0.0,
                        min(
                            room.answer_time_sec * 1000.0,
                            (time.monotonic() - room.round_started_mono) * 1000.0,
                        ),
                    )
                )
                room.current_answers[player_id] = PlayerAnswer(
                    answer_index=raw_idx,
                    elapsed_ms=elapsed_ms,
                    order=len(room.current_answers) + 1,
                )
                answered_event = {
                    "type": "player_answered",
                    "round_number": room.current_round,
                    "player_id": player_id,
                    "answered_count": len(room.current_answers),
                    "total_players": len(room.participants),
                }
                targets = [(p.websocket, answered_event) for p in room.participants.values()]
                if (
                    len(room.current_answers) >= len(room.participants)
                    and room.all_answered_event is not None
                ):
                    room.all_answered_event.set()

        if error_code is not None:
            await _safe_send_json(websocket, {"type": "error", "code": error_code})
            return
        await _send_batch(targets)

    async def _handle_pick_question(
        self,
        room: RuntimeBattleRoom,
        player_id: str,
        websocket: WebSocket,
        msg: dict[str, Any],
    ) -> None:
        question_id = _extract_str_field(msg, "question_id")
        error_code: str | None = None

        async with room.lock:
            if room.phase != "picking_next":
                error_code = "error_invalid_phase"
            elif player_id != room.current_picker_id:
                error_code = "error_not_picker"
            elif question_id is None or question_id not in room.offered_candidate_ids:
                error_code = "error_invalid_question_pick"
            else:
                room.picked_question_id = question_id
                if room.question_picked_event is not None:
                    room.question_picked_event.set()

        if error_code is not None:
            await _safe_send_json(websocket, {"type": "error", "code": error_code})

    async def _handle_rematch(
        self,
        room: RuntimeBattleRoom,
        player_id: str,
        websocket: WebSocket,
        app: FastAPI | None,
    ) -> None:
        error_code: str | None = None
        should_evict_expired = False
        db_expires_at: datetime | None = None

        async with room.lock:
            if self.rooms.get(room.room_code) is not room or room.phase in {"closed", "cancelled"}:
                error_code = "error_room_not_found"
            elif utcnow() >= as_utc(room.expires_at):
                should_evict_expired = True
            elif room.phase != "finished":
                error_code = "error_invalid_phase"
            elif player_id != room.host_id:
                error_code = "error_not_host"
            elif len(room.participants) < MIN_PLAYERS_TO_START:
                error_code = "error_not_enough_players"
            elif len(room.source_questions) < MIN_QUESTIONS_TO_START:
                error_code = "error_not_enough_questions"
            else:
                with open_db_session(app) as db:
                    db_room = db.get(BattleRoom, room.room_id)
                    if db_room is None:
                        error_code = "error_room_not_found"
                    else:
                        db_expires_at = as_utc(db_room.expires_at)
                        room.expires_at = db_expires_at
                        if utcnow() >= room.expires_at:
                            should_evict_expired = True
                        else:
                            db_room.status = "in_progress"
                            db.commit()

                if error_code is None and not should_evict_expired:
                    for p in room.participants.values():
                        p.total_score = 0
                        p.correct_count = 0
                        p.total_time_ms = 0
                    room.phase = "countdown"
                    room.match_task = asyncio.create_task(self._run_match(room, app))

        if should_evict_expired:
            if await self.evict_room(
                room.room_code,
                error_code="error_room_expired",
                close_code=4002,
                only_if_expired=True,
                db_expires_at=db_expires_at,
            ):
                await self._delete_room_in_db(app, room.room_id)
            return
        if error_code is not None:
            await _safe_send_json(websocket, {"type": "error", "code": error_code})


battle_manager = BattleManager()
