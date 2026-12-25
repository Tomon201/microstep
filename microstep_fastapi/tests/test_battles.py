import asyncio
from datetime import timedelta
from typing import Any

import httpx
import pytest
from fastapi.testclient import TestClient

from starlette.websockets import WebSocketDisconnect

from app.core.config import settings
from app.models.battle import Battlefield, BattlefieldQuestion, BattleRoom
from app.models.user import CoinTransaction, User, utcnow
from app.services import battle_ai_generator
from app.services.battle_manager import battle_manager, open_db_session
from tests.conftest import register_and_headers


def _sample_questions(count: int = 3, *, options_count: int = 4) -> list[dict[str, Any]]:
    items: list[dict[str, Any]] = []
    diffs = ["easy", "medium", "hard"]
    for i in range(count):
        opts = [f"Option {i + 1}-{j + 1}" for j in range(options_count)]
        items.append(
            {
                "text": f"Battle question #{i + 1}?",
                "options": opts,
                "correct_index": i % options_count,
                "picker_label": f"Card {i + 1}",
                "difficulty": diffs[i % 3],
            }
        )
    return items


def _create_battlefield(
    client: TestClient,
    headers: dict[str, str],
    *,
    visibility: str = "public",
    answer_time_sec: int = 5,
    pick_time_sec: int = 5,
    scoring_mode: str = "speed_bonus",
    questions: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    resp = client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={
            "title": "SQL Arena",
            "description": "Quick SQL duel",
            "visibility": visibility,
            "answer_time_sec": answer_time_sec,
            "pick_time_sec": pick_time_sec,
            "scoring_mode": scoring_mode,
            "questions": questions if questions is not None else _sample_questions(4),
        },
    )
    assert resp.status_code == 201, resp.text
    return resp.json()


def _register_with_user(client: TestClient, username: str) -> tuple[dict[str, str], dict[str, Any]]:
    resp = client.post(
        "/api/v1/auth/register",
        json={"username": username, "password": "secret123", "display_name": username.capitalize()},
    )
    assert resp.status_code == 201, resp.text
    data = resp.json()
    return {"Authorization": f"Bearer {data['access_token']}"}, data["user"]


def _extract_token(headers: dict[str, str]) -> str:
    return headers["Authorization"].split(" ", 1)[1]


@pytest.fixture(autouse=True)
def _reset_battle_state(monkeypatch: pytest.MonkeyPatch):
    battle_ai_generator.reset_battle_ai_rate_limits()
    monkeypatch.setattr(battle_manager, "countdown_sec", 0.05)
    monkeypatch.setattr(battle_manager, "round_result_pause_sec", 0.05)
    yield
    battle_ai_generator.reset_battle_ai_rate_limits()
    battle_manager.rooms.clear()


def test_battlefield_validation_limits(client: TestClient) -> None:
    headers = register_and_headers(client, "validator")

    # Less than 3 questions
    r = client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Too small", "questions": _sample_questions(2)},
    )
    assert r.status_code == 422

    # Question > 50 words
    q_words = _sample_questions(3)
    q_words[0]["text"] = " ".join(["word"] * 51)
    r = client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Long q words", "questions": q_words},
    )
    assert r.status_code == 422

    # Question > 350 chars
    q_chars = _sample_questions(3)
    q_chars[0]["text"] = "a" * 351
    r = client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Long q chars", "questions": q_chars},
    )
    assert r.status_code == 422

    # Duplicate options
    q_dup = _sample_questions(3)
    q_dup[0]["options"] = ["Same", "Same"]
    q_dup[0]["correct_index"] = 0
    r = client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Dup opts", "questions": q_dup},
    )
    assert r.status_code == 422

    # Option > 400 chars and > 50 words
    q_opt_long = _sample_questions(3)
    q_opt_long[0]["options"] = ["x" * 401, "ok"]
    q_opt_long[0]["correct_index"] = 0
    assert client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Opt chars", "questions": q_opt_long},
    ).status_code == 422

    q_opt_words = _sample_questions(3)
    q_opt_words[0]["options"] = [" ".join(["w"] * 51), "ok"]
    q_opt_words[0]["correct_index"] = 0
    assert client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Opt words", "questions": q_opt_words},
    ).status_code == 422

    # correct_index out of range
    q_idx = _sample_questions(3, options_count=2)
    q_idx[0]["correct_index"] = 2
    assert client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Bad idx", "questions": q_idx},
    ).status_code == 422

    # picker_label > 25 chars and > 3 words
    q_lbl_chars = _sample_questions(3)
    q_lbl_chars[0]["picker_label"] = "a" * 26
    assert client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Lbl chars", "questions": q_lbl_chars},
    ).status_code == 422

    q_lbl_words = _sample_questions(3)
    q_lbl_words[0]["picker_label"] = "one two three four"
    assert client.post(
        "/api/v1/battles/battlefields",
        headers=headers,
        json={"title": "Lbl words", "questions": q_lbl_words},
    ).status_code == 422


def test_battlefield_crud_and_hide_correct_index(client: TestClient) -> None:
    owner_headers = register_and_headers(client, "owner1")
    other_headers = register_and_headers(client, "other1")

    bf = _create_battlefield(client, owner_headers, visibility="public")
    bf_id = bf["id"]
    assert "correct_index" in bf["questions"][0]

    # Non-owner GET must NOT receive correct_index
    pub_resp = client.get(f"/api/v1/battles/battlefields/{bf_id}", headers=other_headers)
    assert pub_resp.status_code == 200
    assert all("correct_index" not in q for q in pub_resp.json()["questions"])

    # Non-owner PUT / DELETE forbidden
    assert client.put(
        f"/api/v1/battles/battlefields/{bf_id}",
        headers=other_headers,
        json={"title": "Hacked"},
    ).status_code == 403
    assert client.delete(f"/api/v1/battles/battlefields/{bf_id}", headers=other_headers).status_code == 403

    # Scope mine vs public
    assert len(client.get("/api/v1/battles/battlefields?scope=mine", headers=owner_headers).json()) == 1
    assert len(client.get("/api/v1/battles/battlefields?scope=mine", headers=other_headers).json()) == 0
    assert client.get("/api/v1/battles/battlefields?scope=mine").status_code == 401
    assert len(client.get("/api/v1/battles/battlefields?scope=public").json()) == 1

    # Owner update & delete
    upd = client.put(
        f"/api/v1/battles/battlefields/{bf_id}",
        headers=owner_headers,
        json={"title": "SQL Arena v2", "questions": _sample_questions(3, options_count=2)},
    )
    assert upd.status_code == 200
    assert upd.json()["title"] == "SQL Arena v2"
    assert len(upd.json()["questions"]) == 3
    assert "correct_index" in upd.json()["questions"][0]

    assert client.delete(f"/api/v1/battles/battlefields/{bf_id}", headers=owner_headers).status_code == 204
    assert client.get(f"/api/v1/battles/battlefields/{bf_id}").status_code == 404


def test_private_battlefield_forbidden_for_non_owner(client: TestClient) -> None:
    owner_headers = register_and_headers(client, "priv_owner")
    other_headers = register_and_headers(client, "priv_other")

    bf = _create_battlefield(client, owner_headers, visibility="code")
    bf_id = bf["id"]

    # Unauthenticated and other users must receive 403
    anon_resp = client.get(f"/api/v1/battles/battlefields/{bf_id}")
    assert anon_resp.status_code == 403
    assert anon_resp.json()["detail"] == "error_forbidden"

    other_resp = client.get(f"/api/v1/battles/battlefields/{bf_id}", headers=other_headers)
    assert other_resp.status_code == 403
    assert other_resp.json()["detail"] == "error_forbidden"

    # Owner still gets full detail including correct_index
    owner_resp = client.get(f"/api/v1/battles/battlefields/{bf_id}", headers=owner_headers)
    assert owner_resp.status_code == 200
    assert "correct_index" in owner_resp.json()["questions"][0]


def test_ai_config_and_billing_rate_limit(client: TestClient, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(settings, "battle_ai_gen_cost", 20)
    monkeypatch.setattr(settings, "battle_ai_cooldown_sec", 8)

    cfg = client.get("/api/v1/battles/ai/config")
    assert cfg.status_code == 200
    cfg_data = cfg.json()
    assert cfg_data["cost"] == 20
    assert cfg_data["min_questions"] == 3
    assert cfg_data["max_questions"] == 10
    assert cfg_data["available"] is True

    headers, user = _register_with_user(client, "ai_user")
    start_balance = user["coins_balance"]

    # Local fallback generates requested questions and deducts coins
    gen = client.post(
        "/api/v1/battles/ai/generate-questions",
        headers=headers,
        json={"topic": "Python lists", "question_count": 4, "options_count": 3, "language": "ru"},
    )
    assert gen.status_code == 200, gen.text
    data = gen.json()
    assert len(data["questions"]) == 4
    assert all(len(q["options"]) == 3 for q in data["questions"])
    assert data["cost_charged"] == 20
    assert data["balance_after"] == start_balance - 20

    # Immediate repeat hits cooldown
    rate_resp = client.post(
        "/api/v1/battles/ai/generate-questions",
        headers=headers,
        json={"topic": "Python dicts", "question_count": 3},
    )
    assert rate_resp.status_code == 429
    assert rate_resp.json()["detail"] == "error_ai_rate_limited"

    # Insufficient balance
    battle_ai_generator.reset_battle_ai_rate_limits()
    poor_headers, poor_user = _register_with_user(client, "poor_user")
    with open_db_session(client.app) as db:
        u = db.get(User, poor_user["id"])
        u.coins_balance = 5
        db.commit()

    insuff = client.post(
        "/api/v1/battles/ai/generate-questions",
        headers=poor_headers,
        json={"topic": "SQL Joins", "question_count": 3},
    )
    assert insuff.status_code == 400
    assert insuff.json()["detail"] == "error_insufficient_balance"


def test_ai_single_shot_and_refund_on_invalid_json(client: TestClient, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(settings, "ai_api_key", "test-key")
    monkeypatch.setattr(settings, "ai_local_fallback", False)
    monkeypatch.setattr(settings, "battle_ai_gen_cost", 25)
    monkeypatch.setattr(settings, "battle_ai_cooldown_sec", 0)

    headers, user = _register_with_user(client, "refund_user")
    call_counter = {"count": 0}
    captured_body: dict[str, Any] = {}

    async def _fake_post(self, url, headers=None, json=None):
        call_counter["count"] += 1
        captured_body.update(json or {})
        request = httpx.Request("POST", url)
        return httpx.Response(
            200,
            request=request,
            json={"choices": [{"message": {"content": "NOT VALID JSON"}}]},
        )

    monkeypatch.setattr(httpx.AsyncClient, "post", _fake_post)

    resp = client.post(
        "/api/v1/battles/ai/generate-questions",
        headers=headers,
        json={"topic": "HTTP Basics", "question_count": 3, "options_count": 4},
    )
    assert resp.status_code == 502
    assert resp.json()["detail"] == "error_ai_generation_failed"
    assert call_counter["count"] == 1  # Strictly 1 LLM call, no retries!
    assert captured_body.get("max_tokens") == min(2800, 3 * 240 + 200)

    with open_db_session(client.app) as db:
        u = db.get(User, user["id"])
        assert u.coins_balance == user["coins_balance"]
        tx_types = [
            tx.tx_type
            for tx in db.query(CoinTransaction).filter(CoinTransaction.user_id == user["id"]).all()
        ]
        assert "battle_ai_generation" in tx_types
        assert "battle_ai_refund" in tx_types


def test_public_and_private_rooms_and_ttl(client: TestClient) -> None:
    headers, user = _register_with_user(client, "room_host")
    bf = _create_battlefield(client, headers, visibility="code")

    priv = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": False},
    )
    assert priv.status_code == 201
    priv_code = priv.json()["room_code"]
    assert len(priv_code) == 4 and priv_code.isdigit()

    pub = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": True, "max_players": 4},
    )
    assert pub.status_code == 201
    pub_code = pub.json()["room_code"]

    # Newly created public room with 0 live WS participants must NOT appear in /rooms/public
    empty_public_list = client.get("/api/v1/battles/rooms/public")
    assert empty_public_list.status_code == 200
    assert pub_code not in [r["room_code"] for r in empty_public_list.json()]

    host_token = _extract_token(headers)
    with client.websocket_connect(f"/api/v1/battles/ws/{pub_code}?token={host_token}") as ws_host:
        _ = ws_host.receive_json()  # lobby_state
        public_list = client.get("/api/v1/battles/rooms/public")
        assert public_list.status_code == 200
        codes = [r["room_code"] for r in public_list.json()]
        assert pub_code in codes
        assert priv_code not in codes

    # Expire the private room and confirm lazy deletion returns 410
    with open_db_session(client.app) as db:
        row = db.query(BattleRoom).filter(BattleRoom.room_code == priv_code).first()
        row.expires_at = utcnow() - timedelta(minutes=1)
        db.commit()

    expired_resp = client.get(f"/api/v1/battles/rooms/{priv_code}")
    assert expired_resp.status_code == 410
    assert expired_resp.json()["detail"] == "error_room_expired"

    # Room is gone from DB now
    assert client.get(f"/api/v1/battles/rooms/{priv_code}").status_code == 404

    # Re-create a public room to verify +15 min in_progress grace window
    pub2 = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": True, "max_players": 4},
    )
    assert pub2.status_code == 201
    pub2_code = pub2.json()["room_code"]

    with open_db_session(client.app) as db:
        pub_row = db.query(BattleRoom).filter(BattleRoom.room_code == pub2_code).first()
        grace_exp = utcnow() - timedelta(minutes=5)
        pub_row.status = "in_progress"
        pub_row.expires_at = grace_exp
        db.commit()
        battle_manager.rooms[pub2_code].phase = "round_question"
        deleted = asyncio.run(battle_manager.cleanup_expired_rooms(db))
        assert deleted == 0
        assert db.query(BattleRoom).filter(BattleRoom.room_code == pub2_code).first() is not None

        # Past +15 min grace MUST be purged
        expired_exp = utcnow() - timedelta(minutes=16)
        pub_row.expires_at = expired_exp
        db.commit()
        deleted_after_grace = asyncio.run(battle_manager.cleanup_expired_rooms(db))
        assert deleted_after_grace == 1
        assert db.query(BattleRoom).filter(BattleRoom.room_code == pub2_code).first() is None
        assert pub2_code not in battle_manager.rooms


def test_websocket_match_flow_and_rematch(client: TestClient) -> None:
    headers, _host = _register_with_user(client, "ws_host")
    host_token = _extract_token(headers)
    guest_resp = client.post("/api/v1/auth/guest")
    assert guest_resp.status_code == 201, guest_resp.text
    p2_token = guest_resp.json()["access_token"]

    bf = _create_battlefield(
        client,
        headers,
        visibility="public",
        answer_time_sec=5,
        pick_time_sec=5,
        scoring_mode="speed_bonus",
        questions=_sample_questions(3, options_count=3),
    )
    room_resp = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": True},
    )
    assert room_resp.status_code == 201
    room_code = room_resp.json()["room_code"]

    with client.websocket_connect(
        f"/api/v1/battles/ws/{room_code}",
        headers={"Authorization": f"Bearer {host_token}"},
    ) as ws1:
        lobby1 = ws1.receive_json()
        assert lobby1["type"] == "lobby_state"
        assert lobby1["can_start"] is False

        with client.websocket_connect(
            f"/api/v1/battles/ws/{room_code}?token={p2_token}"
        ) as ws2:
            _ = ws1.receive_json()  # lobby_state with 2 players
            lobby2 = ws2.receive_json()
            assert lobby2["type"] == "lobby_state"
            assert lobby2["can_start"] is True

            # Start match
            ws1.send_json({"type": "start_match"})
            c1 = ws1.receive_json()
            c2 = ws2.receive_json()
            assert c1["type"] == "countdown" and c2["type"] == "countdown"
            assert c1["total_players"] == 2 and c2["total_players"] == 2

            for rnum in range(1, 4):
                q1 = ws1.receive_json()
                q2 = ws2.receive_json()
                assert q1["type"] == "round_question" and q1["round_number"] == rnum
                assert q1["total_players"] == 2 and q2["total_players"] == 2
                assert "correct_index" not in q1["question"]
                assert "correct_index" not in q2["question"]

                # Submit invalid answer_index first (3 out of 0..2)
                if rnum == 1:
                    ws1.send_json({"type": "submit_answer", "answer_index": 3})
                    err = ws1.receive_json()
                    assert err["type"] == "error" and err["code"] == "error_invalid_answer_index"

                ws1.send_json({"type": "submit_answer", "answer_index": 0})
                assert ws1.receive_json()["type"] == "player_answered"
                assert ws2.receive_json()["type"] == "player_answered"

                ws2.send_json({"type": "submit_answer", "answer_index": 1})
                assert ws1.receive_json()["type"] == "player_answered"
                assert ws2.receive_json()["type"] == "player_answered"

                res1 = ws1.receive_json()
                res2 = ws2.receive_json()
                assert res1["type"] == "round_result" and res2["type"] == "round_result"

                if rnum < 3:
                    pk1 = ws1.receive_json()
                    pk2 = ws2.receive_json()
                    assert pk1["type"] == "picking_next" and pk2["type"] == "picking_next"
                    picker_ws = ws1 if pk1["is_picker"] else ws2
                    picker_msg = pk1 if pk1["is_picker"] else pk2
                    other_msg = pk2 if pk1["is_picker"] else pk1
                    assert other_msg["cards"] == []
                    assert 1 <= len(picker_msg["cards"]) <= 3
                    # Anti-spoiler check
                    for card in picker_msg["cards"]:
                        assert set(card.keys()) == {"question_id", "difficulty", "picker_label", "card_number"}
                    picker_ws.send_json({"type": "pick_question", "question_id": picker_msg["cards"][0]["question_id"]})

            fin1 = ws1.receive_json()
            fin2 = ws2.receive_json()
            assert fin1["type"] == "match_finished" and fin2["type"] == "match_finished"
            assert fin1["can_rematch"] is True

            # Rematch starts countdown again
            ws1.send_json({"type": "rematch"})
            assert ws1.receive_json()["type"] == "countdown"
            assert ws2.receive_json()["type"] == "countdown"

            # Leaving during active match cancels it for remaining player
            ws2.send_json({"type": "leave"})
            # Drain optional round_question before match_cancelled
            seen_cancel = False
            for _ in range(5):
                ev = ws1.receive_json()
                if ev["type"] == "match_cancelled":
                    assert ev["reason"] == "match_cancelled_player_left"
                    seen_cancel = True
                    break
            assert seen_cancel is True


def test_ws_jwt_auth_and_query_spoofing(client: TestClient) -> None:
    headers, user = _register_with_user(client, "auth_ws_user")
    token = _extract_token(headers)
    bf = _create_battlefield(client, headers, visibility="public")
    room_resp = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": True},
    )
    room_code = room_resp.json()["room_code"]

    # Missing token -> error_unauthorized + close code 4401
    with client.websocket_connect(f"/api/v1/battles/ws/{room_code}") as ws:
        err = ws.receive_json()
        assert err == {"type": "error", "code": "error_unauthorized"}
        with pytest.raises(WebSocketDisconnect) as exc_info:
            ws.receive_json()
        assert exc_info.value.code == 4401

    # Invalid token -> error_unauthorized + close code 4401
    with client.websocket_connect(f"/api/v1/battles/ws/{room_code}?token=invalid.jwt.token") as ws:
        err = ws.receive_json()
        assert err == {"type": "error", "code": "error_unauthorized"}
        with pytest.raises(WebSocketDisconnect) as exc_info:
            ws.receive_json()
        assert exc_info.value.code == 4401

    # Spoofed query player_id/display_name must be ignored in favor of authenticated User
    with client.websocket_connect(
        f"/api/v1/battles/ws/{room_code}?token={token}&player_id=fake&display_name=Fake"
    ) as ws:
        lobby = ws.receive_json()
        assert lobby["type"] == "lobby_state"
        assert len(lobby["participants"]) == 1
        p = lobby["participants"][0]
        assert p["player_id"] == user["id"]
        assert p["display_name"] == user["display_name"]


def test_ws_finished_leave_broadcasts_finished_state(client: TestClient) -> None:
    h1, host = _register_with_user(client, "fin_host")
    h2, p2 = _register_with_user(client, "fin_player2")
    t1 = _extract_token(h1)
    t2 = _extract_token(h2)

    bf = _create_battlefield(
        client,
        h1,
        visibility="public",
        answer_time_sec=5,
        pick_time_sec=5,
        questions=_sample_questions(3, options_count=2),
    )
    room_code = client.post(
        "/api/v1/battles/rooms",
        headers=h1,
        json={"battlefield_id": bf["id"], "is_public": True},
    ).json()["room_code"]

    with client.websocket_connect(f"/api/v1/battles/ws/{room_code}?token={t1}") as ws1:
        _ = ws1.receive_json()
        with client.websocket_connect(f"/api/v1/battles/ws/{room_code}?token={t2}") as ws2:
            _ = ws1.receive_json()
            _ = ws2.receive_json()

            ws1.send_json({"type": "start_match"})
            _ = ws1.receive_json()  # countdown
            _ = ws2.receive_json()  # countdown

            for rnum in range(1, 4):
                _ = ws1.receive_json()  # round_question
                _ = ws2.receive_json()
                ws1.send_json({"type": "submit_answer", "answer_index": 0})
                _ = ws1.receive_json()
                _ = ws2.receive_json()
                ws2.send_json({"type": "submit_answer", "answer_index": 1})
                _ = ws1.receive_json()
                _ = ws2.receive_json()
                _ = ws1.receive_json()  # round_result
                _ = ws2.receive_json()
                if rnum < 3:
                    pk1 = ws1.receive_json()
                    pk2 = ws2.receive_json()
                    picker_ws = ws1 if pk1["is_picker"] else ws2
                    picker_msg = pk1 if pk1["is_picker"] else pk2
                    picker_ws.send_json(
                        {"type": "pick_question", "question_id": picker_msg["cards"][0]["question_id"]}
                    )

            fin1 = ws1.receive_json()
            fin2 = ws2.receive_json()
            assert fin1["type"] == "match_finished" and fin2["type"] == "match_finished"

            # Host leaves on finished screen -> player 2 receives finished_state
            ws1.send_json({"type": "leave"})
            state = ws2.receive_json()
            assert state["type"] == "finished_state"
            assert state["host_id"] == p2["id"]
            assert state["can_rematch"] is False
            assert state["left_player_id"] == host["id"]
            assert len(state["participants"]) == 1
            assert state["participants"][0]["player_id"] == p2["id"]
            assert state["participants"][0]["is_host"] is True


def test_ai_refund_on_under_min_questions_and_cancelled(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    import json as _json

    monkeypatch.setattr(settings, "ai_api_key", "test-key")
    monkeypatch.setattr(settings, "ai_local_fallback", False)
    monkeypatch.setattr(settings, "battle_ai_gen_cost", 25)
    monkeypatch.setattr(settings, "battle_ai_cooldown_sec", 0)

    headers, user = _register_with_user(client, "refund_min_user")
    call_counter = {"count": 0}

    two_valid = [
        {"text": "Q1?", "options": ["A", "B"], "correct_index": 0, "difficulty": "easy", "picker_label": "L1"},
        {"text": "Q2?", "options": ["C", "D"], "correct_index": 1, "difficulty": "easy", "picker_label": "L2"},
    ]

    async def _fake_post_under_min(self, url, headers=None, json=None):
        call_counter["count"] += 1
        request = httpx.Request("POST", url)
        return httpx.Response(
            200,
            request=request,
            json={"choices": [{"message": {"content": _json.dumps(two_valid)}}]},
        )

    monkeypatch.setattr(httpx.AsyncClient, "post", _fake_post_under_min)

    resp = client.post(
        "/api/v1/battles/ai/generate-questions",
        headers=headers,
        json={"topic": "SQL Basics", "question_count": 3, "options_count": 2},
    )
    assert resp.status_code == 502
    assert resp.json()["detail"] == "error_ai_generation_failed"
    assert call_counter["count"] == 1

    with open_db_session(client.app) as db:
        assert db.get(User, user["id"]).coins_balance == user["coins_balance"]

    # Direct test for asyncio.CancelledError propagation + guaranteed refund
    async def _fake_cancelled(req):
        raise asyncio.CancelledError()

    monkeypatch.setattr(battle_ai_generator, "_call_llm_single_shot", _fake_cancelled)
    battle_ai_generator.reset_battle_ai_rate_limits()

    with open_db_session(client.app) as db:
        with pytest.raises(asyncio.CancelledError):
            asyncio.run(
                battle_ai_generator.generate_battle_questions_with_billing(
                    db,
                    user["id"],
                    battle_ai_generator.GenerateBattleQuestionsRequest(
                        topic="Cancelled Test",
                        question_count=3,
                        options_count=2,
                    ),
                )
            )
    with open_db_session(client.app) as db:
        assert db.get(User, user["id"]).coins_balance == user["coins_balance"]
        refund_txs = [
            tx
            for tx in db.query(CoinTransaction)
            .filter(CoinTransaction.user_id == user["id"], CoinTransaction.tx_type == "battle_ai_refund")
            .all()
        ]
        assert len(refund_txs) == 2


def test_on_startup_purges_all_rooms_and_preserves_battlefields(client: TestClient) -> None:
    headers = register_and_headers(client, "startup_host")
    bf = _create_battlefield(client, headers, visibility="public")
    room_resp = client.post(
        "/api/v1/battles/rooms",
        headers=headers,
        json={"battlefield_id": bf["id"], "is_public": True},
    )
    assert room_resp.status_code == 201

    asyncio.run(battle_manager.on_startup(client.app))

    with open_db_session(client.app) as db:
        assert db.query(BattleRoom).count() == 0
        assert db.query(Battlefield).filter(Battlefield.id == bf["id"]).first() is not None
        assert (
            db.query(BattlefieldQuestion)
            .filter(BattlefieldQuestion.battlefield_id == bf["id"])
            .count()
            == len(bf["questions"])
        )
