from fastapi.testclient import TestClient
from tests.conftest import register_and_headers


def test_quizlet_mastery_mistakes_workout_ai_and_sync(client: TestClient) -> None:
    headers = register_and_headers(client, "quizmaster")

    # Create Folder & Module
    folder = client.post(
        "/api/v1/folders",
        headers=headers,
        json={"title": "IT English", "description": "Tech vocabulary", "is_public": True},
    )
    assert folder.status_code == 201
    folder_id = folder.json()["id"]

    module = client.post(
        "/api/v1/modules",
        headers=headers,
        json={"title": "Backend Terms", "folder_id": folder_id, "is_public": True},
    )
    assert module.status_code == 201
    module_id = module.json()["id"]

    # Smart import with custom [niko] delimiter
    raw_cards = "idempotent[niko]идемпотентный\nlatency[niko]задержка\nmalformed line\nthroughput[niko]пропускная способность"
    imported = client.post(
        f"/api/v1/modules/{module_id}/smart-import",
        headers=headers,
        json={"raw_text": raw_cards, "term_delimiter": "[niko]", "card_delimiter": "\n"},
    )
    assert imported.status_code == 200
    terms = imported.json()["terms"]
    assert len(terms) == 3
    assert imported.json()["mastery"] == {
        "new_count": 3,
        "learning_count": 0,
        "mastered_count": 0,
        "mastered_percent": 0.0,
    }

    # Favorite term 0
    fav_resp = client.post(f"/api/v1/modules/{module_id}/terms/{terms[0]['id']}/favorite", headers=headers)
    assert fav_resp.status_code == 200
    assert fav_resp.json()["is_favorite"] is True

    # Submit Quizlet Learn session: term 0 mastered, term 1 mistake (hard_term_ids)
    session_resp = client.post(
        f"/api/v1/modules/{module_id}/sessions",
        headers=headers,
        json={
            "mode": "learn",
            "only_favorites": False,
            "total_cards": 3,
            "learned_count": 1,
            "mistakes_count": 1,
            "mastered_term_ids": [terms[0]["id"]],
            "hard_term_ids": [terms[1]["id"]],
            "duration_seconds": 120,
        },
    )
    assert session_resp.status_code == 200
    sess_json = session_resp.json()
    assert sess_json["xp_awarded"] == 15
    assert sess_json["mastery"]["mastered_count"] == 1
    assert sess_json["mastery"]["learning_count"] == 1
    assert sess_json["mastery"]["new_count"] == 1

    # v9 'Работа над ошибками': mistake from Quizlet session appears in queue, then resolved!
    mistakes_queue = client.get("/api/v1/mistakes", headers=headers)
    assert mistakes_queue.status_code == 200
    mq_json = mistakes_queue.json()
    assert mq_json["total_unresolved"] == 1
    mistake_id = mq_json["items"][0]["id"]
    assert mq_json["items"][0]["source_type"] == "flashcard"

    fix_resp = client.post(
        "/api/v1/mistakes/complete-session",
        headers=headers,
        json={"resolved_mistake_ids": [mistake_id], "duration_seconds": 90},
    )
    assert fix_resp.status_code == 200
    assert fix_resp.json()["resolved_count"] == 1
    assert fix_resp.json()["remaining_unresolved"] == 0
    assert fix_resp.json()["xp_awarded"] == 20

    # Fixing flashcard mistake promoted term 1 to 'mastered' (now 2/3 mastered!)
    mod_after = client.get(f"/api/v1/modules/{module_id}", headers=headers)
    assert mod_after.status_code == 200
    assert mod_after.json()["mastery"]["mastered_count"] == 2

    # AI Course Generation (v9: 5 lessons, each includes key_terms for flashcards)
    ai_resp = client.post(
        "/api/v1/ai/generate-course-from-file",
        headers=headers,
        data={
            "topic": "Основы SQL и Neon Postgres",
            "difficulty": "beginner",
            "language": "ru",
            "lessons_count": "5",
            "extra_prompt": "Сделай акцент на индексы",
            "save_immediately": "true",
            "is_public": "true",
        },
        files={"file": ("notes.txt", "SELECT, JOIN, GROUP BY и индексы B-Tree".encode("utf-8"), "text/plain")},
    )
    assert ai_resp.status_code == 200, ai_resp.text
    ai_data = ai_resp.json()
    assert len(ai_data["draft"]["lessons"]) == 5
    assert len(ai_data["draft"]["lessons"][0]["key_terms"]) >= 2

    # Local media upload fallback + Hive offline sync (including v9 term_status_updates)
    png_1x1 = (
        b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01"
        b"\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\nIDATx\x9cc\x00\x01"
        b"\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82"
    )
    media = client.post(
        "/api/v1/media/upload",
        headers=headers,
        data={"folder": "avatars"},
        files={"file": ("avatar.png", png_1x1, "image/png")},
    )
    assert media.status_code == 200
    assert "/local-media/avatars/" in media.json()["url"]

    sync = client.post(
        "/api/v1/sync/offline",
        headers=headers,
        json={
            "completed_lessons": [],
            "favorite_toggles": [{"term_id": terms[2]["id"], "is_favorite": True}],
            "term_status_updates": [{"term_id": terms[2]["id"], "status": "mastered"}],
            "resolved_mistake_ids": [],
            "quizlet_sessions": [],
        },
    )
    assert sync.status_code == 200
    assert sync.json()["synced_favorites"] == 1
    assert sync.json()["synced_term_statuses"] == 1
