from datetime import timedelta
import secrets
from typing import Annotated, Literal, Union

from fastapi import APIRouter, Depends, HTTPException, Query, WebSocket, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session, joinedload

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user, get_optional_user
from app.models.battle import (
    Battlefield,
    BattlefieldQuestion,
    BattleRoom,
)
from app.models.user import User, utcnow
from app.schemas.battles import (
    BattleAIConfigResponse,
    BattlefieldCreateRequest,
    BattlefieldOwnerDetailResponse,
    BattlefieldPublicDetailResponse,
    BattlefieldSummaryResponse,
    BattlefieldUpdateRequest,
    BattleQuestionOwnerResponse,
    BattleQuestionPublicResponse,
    BattleRoomCheckResponse,
    BattleRoomCreatedResponse,
    BattleRoomCreateRequest,
    GenerateBattleQuestionsRequest,
    GenerateBattleQuestionsResponse,
    MIN_BATTLEFIELD_QUESTIONS,
    PublicBattleRoomResponse,
)
from app.services.battle_ai_generator import (
    generate_battle_questions_with_billing,
    is_battle_ai_available,
)
from app.services.battle_manager import (
    ROOM_TTL_MINUTES,
    as_utc,
    battle_manager,
)

router = APIRouter(prefix="/battles", tags=["Battles (Online FFA)"])


def _build_battlefield_summary(
    bf: Battlefield,
    *,
    current_user: User | None,
    questions_count: int | None = None,
) -> BattlefieldSummaryResponse:
    q_count = questions_count if questions_count is not None else len(bf.questions)
    return BattlefieldSummaryResponse(
        id=bf.id,
        owner_id=bf.owner_id,
        owner_display_name=bf.owner.display_name if bf.owner else "User",
        is_owner=current_user is not None and bf.owner_id == current_user.id,
        title=bf.title,
        description=bf.description,
        visibility=bf.visibility,  # type: ignore[arg-type]
        answer_time_sec=bf.answer_time_sec,
        pick_time_sec=bf.pick_time_sec,
        scoring_mode=bf.scoring_mode,  # type: ignore[arg-type]
        max_questions=bf.max_questions,
        questions_count=q_count,
        created_at=as_utc(bf.created_at),
        updated_at=as_utc(bf.updated_at),
    )


def _build_owner_detail(bf: Battlefield, current_user: User) -> BattlefieldOwnerDetailResponse:
    summary = _build_battlefield_summary(bf, current_user=current_user)
    return BattlefieldOwnerDetailResponse(
        **summary.model_dump(),
        questions=[
            BattleQuestionOwnerResponse(
                id=q.id,
                text=q.text,
                options=list(q.options_json),
                correct_index=q.correct_index,
                picker_label=q.picker_label,
                difficulty=q.difficulty,  # type: ignore[arg-type]
                order_index=q.order_index,
            )
            for q in bf.questions
        ],
    )


def _build_public_detail(bf: Battlefield, current_user: User | None) -> BattlefieldPublicDetailResponse:
    summary = _build_battlefield_summary(bf, current_user=current_user)
    return BattlefieldPublicDetailResponse(
        **summary.model_dump(),
        questions=[
            BattleQuestionPublicResponse(
                id=q.id,
                text=q.text,
                options=list(q.options_json),
                picker_label=q.picker_label,
                difficulty=q.difficulty,  # type: ignore[arg-type]
                order_index=q.order_index,
            )
            for q in bf.questions
        ],
    )


def _generate_unique_room_code(db: Session) -> str:
    existing_codes = set(db.scalars(select(BattleRoom.room_code))) | set(battle_manager.rooms.keys())
    for _ in range(100):
        candidate = f"{secrets.randbelow(10000):04d}"
        if candidate not in existing_codes:
            return candidate
    raise HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="error_room_code_exhausted",
    )


# ---------------------------------------------------------------------------
# BATTLEFIELDS CRUD
# ---------------------------------------------------------------------------
@router.get("/battlefields", response_model=list[BattlefieldSummaryResponse])
def list_battlefields(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
    scope: Literal["public", "mine"] = Query(default="public"),
) -> list[BattlefieldSummaryResponse]:
    stmt = select(Battlefield).options(joinedload(Battlefield.owner))
    if scope == "mine":
        if current_user is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="error_unauthorized",
            )
        stmt = stmt.where(Battlefield.owner_id == current_user.id)
    else:
        stmt = stmt.where(Battlefield.visibility == "public")

    battlefields = list(db.scalars(stmt.order_by(Battlefield.updated_at.desc())).unique())
    counts_by_id: dict[str, int] = {}
    if battlefields:
        rows = db.execute(
            select(BattlefieldQuestion.battlefield_id, func.count(BattlefieldQuestion.id))
            .where(BattlefieldQuestion.battlefield_id.in_([b.id for b in battlefields]))
            .group_by(BattlefieldQuestion.battlefield_id)
        ).all()
        counts_by_id = {r[0]: int(r[1]) for r in rows}

    return [
        _build_battlefield_summary(
            bf,
            current_user=current_user,
            questions_count=counts_by_id.get(bf.id, 0),
        )
        for bf in battlefields
    ]


@router.post(
    "/battlefields",
    response_model=BattlefieldOwnerDetailResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_battlefield(
    payload: BattlefieldCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> BattlefieldOwnerDetailResponse:
    bf = Battlefield(
        owner_id=current_user.id,
        title=payload.title,
        description=payload.description,
        visibility=payload.visibility,
        answer_time_sec=payload.answer_time_sec,
        pick_time_sec=payload.pick_time_sec,
        scoring_mode=payload.scoring_mode,
        max_questions=payload.max_questions,
    )
    db.add(bf)
    db.flush()

    for idx, q in enumerate(payload.questions):
        db.add(
            BattlefieldQuestion(
                battlefield_id=bf.id,
                text=q.text,
                options_json=q.options,
                correct_index=q.correct_index,
                picker_label=q.picker_label,
                difficulty=q.difficulty,
                order_index=idx,
            )
        )

    db.commit()
    bf = db.scalar(
        select(Battlefield)
        .options(joinedload(Battlefield.owner), joinedload(Battlefield.questions))
        .where(Battlefield.id == bf.id)
    )
    assert bf is not None
    return _build_owner_detail(bf, current_user)


@router.get(
    "/battlefields/{battlefield_id}",
    response_model=Union[BattlefieldOwnerDetailResponse, BattlefieldPublicDetailResponse],
)
def get_battlefield(
    battlefield_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> BattlefieldOwnerDetailResponse | BattlefieldPublicDetailResponse:
    bf = db.scalar(
        select(Battlefield)
        .options(joinedload(Battlefield.owner), joinedload(Battlefield.questions))
        .where(Battlefield.id == battlefield_id)
    )
    if bf is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="error_battlefield_not_found",
        )

    if current_user is not None and bf.owner_id == current_user.id:
        return _build_owner_detail(bf, current_user)
    if bf.visibility != "public":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="error_forbidden",
        )
    return _build_public_detail(bf, current_user)


@router.put("/battlefields/{battlefield_id}", response_model=BattlefieldOwnerDetailResponse)
def update_battlefield(
    battlefield_id: str,
    payload: BattlefieldUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> BattlefieldOwnerDetailResponse:
    bf = db.scalar(
        select(Battlefield)
        .options(joinedload(Battlefield.owner), joinedload(Battlefield.questions))
        .where(Battlefield.id == battlefield_id)
    )
    if bf is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="error_battlefield_not_found",
        )
    if bf.owner_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="error_forbidden",
        )

    updates = payload.model_dump(exclude_unset=True)
    new_questions = updates.pop("questions", None)
    for field, value in updates.items():
        if value is None and field != "max_questions":
            continue
        setattr(bf, field, value)

    if new_questions is not None:
        for old_q in list(bf.questions):
            db.delete(old_q)
        db.flush()
        for idx, q in enumerate(payload.questions or []):
            db.add(
                BattlefieldQuestion(
                    battlefield_id=bf.id,
                    text=q.text,
                    options_json=q.options,
                    correct_index=q.correct_index,
                    picker_label=q.picker_label,
                    difficulty=q.difficulty,
                    order_index=idx,
                )
            )

    db.commit()
    bf = db.scalar(
        select(Battlefield)
        .options(joinedload(Battlefield.owner), joinedload(Battlefield.questions))
        .where(Battlefield.id == bf.id)
    )
    assert bf is not None
    return _build_owner_detail(bf, current_user)


@router.delete("/battlefields/{battlefield_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_battlefield(
    battlefield_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    bf = db.get(Battlefield, battlefield_id)
    if bf is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="error_battlefield_not_found",
        )
    if bf.owner_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="error_forbidden",
        )
    await battle_manager.cleanup_rooms_for_battlefield(battlefield_id)
    db.delete(bf)
    db.commit()


# ---------------------------------------------------------------------------
# ECONOMICAL AI QUESTION GENERATION
# ---------------------------------------------------------------------------
@router.get("/ai/config", response_model=BattleAIConfigResponse)
def get_battle_ai_config() -> BattleAIConfigResponse:
    return BattleAIConfigResponse(
        cost=max(0, settings.battle_ai_gen_cost),
        cooldown_sec=max(0, settings.battle_ai_cooldown_sec),
        available=is_battle_ai_available(),
    )


@router.post("/ai/generate-questions", response_model=GenerateBattleQuestionsResponse)
async def generate_battle_questions(
    payload: GenerateBattleQuestionsRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> GenerateBattleQuestionsResponse:
    return await generate_battle_questions_with_billing(db, current_user.id, payload)


# ---------------------------------------------------------------------------
# ROOMS & PUBLIC LOBBY LIST
# ---------------------------------------------------------------------------
@router.post("/rooms", response_model=BattleRoomCreatedResponse, status_code=status.HTTP_201_CREATED)
async def create_battle_room(
    payload: BattleRoomCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> BattleRoomCreatedResponse:
    await battle_manager.cleanup_expired_rooms(db)

    bf = db.scalar(
        select(Battlefield)
        .options(joinedload(Battlefield.questions))
        .where(Battlefield.id == payload.battlefield_id)
    )
    if bf is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="error_battlefield_not_found",
        )
    if bf.visibility != "public" and bf.owner_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="error_forbidden",
        )
    if len(bf.questions) < MIN_BATTLEFIELD_QUESTIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="error_not_enough_questions",
        )

    now = utcnow()
    expires_at = now + timedelta(minutes=ROOM_TTL_MINUTES)
    room_code = _generate_unique_room_code(db)

    room_row = BattleRoom(
        room_code=room_code,
        battlefield_id=bf.id,
        host_id=current_user.id,
        is_public=payload.is_public,
        status="lobby",
        max_players=payload.max_players,
        created_at=now,
        expires_at=expires_at,
    )
    db.add(room_row)
    db.commit()

    room_row = db.scalar(
        select(BattleRoom)
        .options(joinedload(BattleRoom.battlefield), joinedload(BattleRoom.host))
        .where(BattleRoom.id == room_row.id)
    )
    assert room_row is not None
    battle_manager.register_room(room_row)

    return BattleRoomCreatedResponse(
        id=room_row.id,
        room_code=room_row.room_code,
        battlefield_id=room_row.battlefield_id,
        host_id=room_row.host_id,
        is_public=room_row.is_public,
        status=room_row.status,  # type: ignore[arg-type]
        max_players=room_row.max_players,
        created_at=as_utc(room_row.created_at),
        expires_at=as_utc(room_row.expires_at),
    )


@router.get("/rooms/public", response_model=list[PublicBattleRoomResponse])
async def list_public_battle_rooms(
    db: Annotated[Session, Depends(get_db)],
) -> list[PublicBattleRoomResponse]:
    await battle_manager.cleanup_expired_rooms(db)
    now = utcnow()

    rooms = list(
        db.scalars(
            select(BattleRoom)
            .options(
                joinedload(BattleRoom.battlefield),
                joinedload(BattleRoom.host),
                joinedload(BattleRoom.participants),
            )
            .where(
                BattleRoom.is_public.is_(True),
                BattleRoom.status == "lobby",
                BattleRoom.expires_at > now,
            )
            .order_by(BattleRoom.created_at.desc())
        ).unique()
    )

    result: list[PublicBattleRoomResponse] = []
    hosts_to_persist = False
    for room in rooms:
        runtime = battle_manager.rooms.get(room.room_code)
        if runtime is None or runtime.phase != "lobby":
            continue
        async with runtime.lock:
            if (
                battle_manager.rooms.get(room.room_code) is not runtime
                or runtime.phase != "lobby"
            ):
                continue
            runtime.expires_at = as_utc(room.expires_at)
            p_count = len(runtime.participants)
            if not (1 <= p_count < room.max_players):
                continue
            if runtime.host_id not in runtime.participants:
                runtime.host_id = next(iter(runtime.participants.keys()))
                room.host_id = runtime.host_id
                hosts_to_persist = True
            host_name = runtime.participants[runtime.host_id].display_name
        bf = room.battlefield
        result.append(
            PublicBattleRoomResponse(
                room_code=room.room_code,
                battlefield_id=bf.id,
                battlefield_title=bf.title,
                battlefield_description=bf.description,
                host_display_name=host_name,
                participants_count=p_count,
                max_players=room.max_players,
                answer_time_sec=bf.answer_time_sec,
                scoring_mode=bf.scoring_mode,  # type: ignore[arg-type]
                expires_at=as_utc(room.expires_at),
            )
        )
    if hosts_to_persist:
        db.commit()
    return result


@router.get("/rooms/{room_code}", response_model=BattleRoomCheckResponse)
async def get_battle_room_status(
    room_code: str,
    db: Annotated[Session, Depends(get_db)],
) -> BattleRoomCheckResponse:
    room = db.scalar(
        select(BattleRoom)
        .options(
            joinedload(BattleRoom.battlefield),
            joinedload(BattleRoom.host),
            joinedload(BattleRoom.participants),
        )
        .where(BattleRoom.room_code == room_code.strip())
    )
    if room is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="error_room_not_found",
        )

    if await battle_manager.check_and_expire_single_room(db, room):
        raise HTTPException(
            status_code=status.HTTP_410_GONE,
            detail="error_room_expired",
        )

    runtime = battle_manager.rooms.get(room.room_code)
    effective_status = runtime.db_status if runtime is not None else room.status
    p_count = battle_manager.get_active_participant_count(room.room_code, len(room.participants))
    host_id = runtime.host_id if runtime is not None else room.host_id
    host_name = room.host.display_name if room.host else "Host"
    if runtime is not None and runtime.host_id in runtime.participants:
        host_name = runtime.participants[runtime.host_id].display_name

    if effective_status != "lobby":
        can_join = False
        error_code: str | None = "error_match_started"
    elif p_count >= room.max_players:
        can_join = False
        error_code = "error_room_full"
    else:
        can_join = True
        error_code = None

    bf = room.battlefield
    return BattleRoomCheckResponse(
        room_code=room.room_code,
        battlefield_id=bf.id,
        battlefield_title=bf.title,
        battlefield_description=bf.description,
        host_id=host_id,
        host_display_name=host_name,
        is_public=room.is_public,
        status=effective_status,  # type: ignore[arg-type]
        participants_count=p_count,
        max_players=room.max_players,
        answer_time_sec=bf.answer_time_sec,
        pick_time_sec=bf.pick_time_sec,
        scoring_mode=bf.scoring_mode,  # type: ignore[arg-type]
        expires_at=as_utc(room.expires_at),
        can_join=can_join,
        error_code=error_code,
    )


# ---------------------------------------------------------------------------
# REAL-TIME WEBSOCKET
# ---------------------------------------------------------------------------
@router.websocket("/ws/{room_code}")
async def battle_room_websocket(
    websocket: WebSocket,
    room_code: str,
    token: str | None = Query(default=None),
) -> None:
    auth_header = websocket.headers.get("authorization", "").strip()
    bearer_token: str | None = None
    if auth_header.lower().startswith("bearer "):
        bearer_token = auth_header[7:].strip() or None
    resolved_token = bearer_token or (token.strip() if token else None)
    await battle_manager.handle_websocket(
        websocket,
        room_code=room_code,
        token=resolved_token,
    )
