from fastapi.testclient import TestClient
from sqlalchemy import create_engine, inspect, text

from app.core.migrations import run_safe_schema_migrations
from tests.conftest import register_and_headers


def test_safe_schema_migration_on_legacy_sqlite(tmp_path) -> None:
    db_file = tmp_path / "legacy_v9.db"
    eng = create_engine(f"sqlite:///{db_file.as_posix()}")

    with eng.begin() as conn:
        conn.execute(
            text(
                """
                CREATE TABLE users (
                    id VARCHAR(36) PRIMARY KEY,
                    username VARCHAR(64) NOT NULL,
                    password_hash VARCHAR(256) NOT NULL,
                    display_name VARCHAR(100) NOT NULL
                )
                """
            )
        )
        conn.execute(
            text(
                """
                CREATE TABLE courses (
                    id VARCHAR(36) PRIMARY KEY,
                    author_id VARCHAR(36) NOT NULL,
                    title VARCHAR(200) NOT NULL
                )
                """
            )
        )
        conn.execute(
            text(
                """
                CREATE TABLE lessons (
                    id VARCHAR(36) PRIMARY KEY,
                    course_id VARCHAR(36) NOT NULL,
                    title VARCHAR(200) NOT NULL
                )
                """
            )
        )
        conn.execute(
            text(
                """
                CREATE TABLE folders (
                    id VARCHAR(36) PRIMARY KEY,
                    owner_id VARCHAR(36) NOT NULL,
                    title VARCHAR(200) NOT NULL
                )
                """
            )
        )
        conn.execute(
            text("INSERT INTO users (id, username, password_hash, display_name) VALUES ('u1', 'olduser', 'h', 'Old')")
        )
        conn.execute(text("INSERT INTO courses (id, author_id, title) VALUES ('c1', 'u1', 'Legacy Course')"))

    applied_first = run_safe_schema_migrations(eng)
    assert len(applied_first) == 9

    # Idempotent second run applies nothing
    applied_second = run_safe_schema_migrations(eng)
    assert applied_second == []

    insp = inspect(eng)
    assert "is_guest" in {c["name"] for c in insp.get_columns("users")}
    assert {"is_draft", "enrolled_count"}.issubset({c["name"] for c in insp.get_columns("courses")})
    assert {"module_id", "lesson_type", "video_url", "examples"}.issubset({c["name"] for c in insp.get_columns("lessons")})
    assert {"color_hex", "icon_name"}.issubset({c["name"] for c in insp.get_columns("folders")})

    with eng.connect() as conn:
        row = conn.execute(text("SELECT is_guest FROM users WHERE id='u1'")).fetchone()
        assert row is not None and row[0] in (0, False)
        crow = conn.execute(text("SELECT is_draft, enrolled_count FROM courses WHERE id='c1'")).fetchone()
        assert crow is not None and crow[0] in (0, False) and crow[1] == 0

    eng.dispose()


def test_guest_auth_email_login_and_kk_settings(client: TestClient) -> None:
    guest_resp = client.post("/api/v1/auth/guest")
    assert guest_resp.status_code == 201, guest_resp.text
    guest_data = guest_resp.json()
    assert guest_data["user"]["is_guest"] is True
    guest_headers = {"Authorization": f"Bearer {guest_data['access_token']}"}

    # Upgrade guest to full user with email, username, password
    bind_resp = client.post(
        "/api/v1/auth/bind-email",
        headers=guest_headers,
        json={
            "email": "arman@microstep.kz",
            "username": "arman_kz",
            "password": "strongPassword1",
            "display_name": "Арман",
        },
    )
    assert bind_resp.status_code == 200, bind_resp.text
    assert bind_resp.json()["is_guest"] is False
    assert bind_resp.json()["email"] == "arman@microstep.kz"

    # Login by email
    login_resp = client.post(
        "/api/v1/auth/login",
        json={"username": "arman@microstep.kz", "password": "strongPassword1"},
    )
    assert login_resp.status_code == 200, login_resp.text
    assert login_resp.json()["user"]["username"] == "arman_kz"

    # Kazakh locale setting
    lang_resp = client.patch(
        "/api/v1/profile/settings",
        headers=guest_headers,
        json={"preferred_lang": "kk"},
    )
    assert lang_resp.status_code == 200
    assert lang_resp.json()["preferred_lang"] == "kk"


def test_courses_modules_bookmarks_three_task_types_and_achievements(client: TestClient) -> None:
    author_headers = register_and_headers(client, "creator")
    student_headers = register_and_headers(client, "learner")

    # Create course with modules, draft=False, examples, and all 3 task types
    create_resp = client.post(
        "/api/v1/courses",
        headers=author_headers,
        json={
            "title": "Python за 5 минут",
            "description": "Курс с 3 типами заданий",
            "category": "Программирование",
            "difficulty": "beginner",
            "is_public": True,
            "is_draft": False,
            "modules": [
                {
                    "title": "Модуль 1: Основы",
                    "lessons": [
                        {
                            "title": "Переменные и типы",
                            "lesson_type": "theory",
                            "theory_markdown": "# Введение\nPython прост и выразителен.",
                            "examples": [
                                {
                                    "title": "Пример кода",
                                    "code": "x = 42\nprint(x)",
                                    "language": "python",
                                    "explanation": "Присваивание переменной",
                                }
                            ],
                            "quizzes": [
                                {
                                    "question": "Что выведет print(2 + 3)?",
                                    "question_type": "single_choice",
                                    "code_snippet": "print(2 + 3)",
                                    "options": ["5", "23", "Ошибка"],
                                    "correct_option_index": 0,
                                },
                                {
                                    "question": "Сопоставьте типы данных",
                                    "question_type": "matching",
                                    "pairs": [
                                        {"left": "42", "right": "int"},
                                        {"left": "'hi'", "right": "str"},
                                    ],
                                },
                                {
                                    "question": "Для чего используется print()?",
                                    "question_type": "self_check",
                                    "reference_answer": "Для вывода данных в консоль.",
                                },
                            ],
                        }
                    ],
                }
            ],
        },
    )
    assert create_resp.status_code == 201, create_resp.text
    course = create_resp.json()
    course_id = course["id"]
    lesson_id = course["lessons"][0]["id"]
    assert len(course["modules"]) == 1
    assert course["lessons_count"] == 1

    # Reorder structure via PUT /structure (add second module and move lesson)
    struct_resp = client.put(
        f"/api/v1/courses/{course_id}/structure",
        headers=author_headers,
        json={
            "modules": [
                {"id": course["modules"][0]["id"], "title": "Модуль 1: Старт", "order_index": 1},
                {"id": None, "title": "Модуль 2: Практика", "order_index": 2},
            ],
            "lesson_orders": [
                {"lesson_id": lesson_id, "module_temp_index": 1, "order_index": 1},
            ],
        },
    )
    assert struct_resp.status_code == 200, struct_resp.text
    struct_data = struct_resp.json()
    assert len(struct_data["modules"]) == 2
    assert struct_data["lessons"][0]["module_id"] == struct_data["modules"][1]["id"]

    # Bookmark course & fetch bookmarked list
    bm_add = client.post(f"/api/v1/courses/{course_id}/bookmark", headers=student_headers)
    assert bm_add.status_code == 200
    assert bm_add.json()["is_bookmarked"] is True

    feed_bm = client.get("/api/v1/courses?bookmarked=true", headers=student_headers)
    assert feed_bm.status_code == 200
    assert len(feed_bm.json()["items"]) == 1
    assert feed_bm.json()["items"][0]["is_bookmarked"] is True

    # Complete lesson -> completes 1-lesson course -> unlocks 'first_course' achievement!
    comp = client.post(
        f"/api/v1/courses/{course_id}/lessons/{lesson_id}/complete",
        headers=student_headers,
        json={"score": 3, "max_score": 3, "time_spent_seconds": 240, "mistakes": []},
    )
    assert comp.status_code == 200, comp.text
    comp_data = comp.json()
    assert comp_data["accuracy_percent"] == 100.0
    assert comp_data["streak_updated_today"] is True
    unlocked_codes = {a["code"] for a in comp_data["unlocked_achievements"]}
    assert "first_course" in unlocked_codes

    # Check Profile dashboard & stats periods
    prof = client.get("/api/v1/profile/me", headers=student_headers)
    assert prof.status_code == 200
    prof_data = prof.json()
    assert prof_data["stats"]["bookmarked_courses_count"] == 1
    assert prof_data["stats"]["completed_courses_count"] == 1
    assert prof_data["stats"]["average_score_percent"] == 100.0
    assert any(a["code"] == "first_course" and a["is_unlocked"] for a in prof_data["achievements"])

    for period in ("week", "month", "year"):
        st = client.get(f"/api/v1/profile/stats?period={period}", headers=student_headers)
        assert st.status_code == 200, st.text
        assert st.json()["period"] == period
        assert len(st.json()["bars"]) > 0

    # Wallet tenge packs & pack_600 simulated purchase
    wallet = client.get("/api/v1/wallet", headers=student_headers)
    assert wallet.status_code == 200
    w_data = wallet.json()
    assert "Цены условные" in w_data["disclaimer"]
    assert any(p["pack_id"] == "pack_600" and p["price_kzt"] == 2000 for p in w_data["packs"])

    buy_600 = client.post(
        "/api/v1/wallet/purchase-simulated",
        headers=student_headers,
        json={"pack_id": "pack_600"},
    )
    assert buy_600.status_code == 200
    assert buy_600.json()["added_coins"] == 600

    # Remove bookmark
    bm_del = client.delete(f"/api/v1/courses/{course_id}/bookmark", headers=student_headers)
    assert bm_del.status_code == 200
    assert bm_del.json()["is_bookmarked"] is False


def test_ai_three_task_types_colored_folders_smart_import_and_media(client: TestClient) -> None:
    headers = register_and_headers(client, "aibuilder")

    # AI generation with learning_goals, extra_prompt, kk & ru
    ai_ru = client.post(
        "/api/v1/ai/generate-course",
        headers=headers,
        json={
            "topic": "Декораторы в Python",
            "difficulty": "intermediate",
            "language": "ru",
            "lessons_count": 5,
            "learning_goals": ["Понять тему", "Практика"],
            "extra_prompt": "Больше примеров кода с замыканиями",
            "save_immediately": False,
        },
    )
    assert ai_ru.status_code == 200, ai_ru.text
    lessons = ai_ru.json()["draft"]["lessons"]
    assert len(lessons) == 5
    q_types = {q["question_type"] for les in lessons for q in les["quizzes"]}
    assert {"single_choice", "matching", "self_check"}.issubset(q_types)
    assert len(lessons[0]["examples"]) >= 1

    ai_kk = client.post(
        "/api/v1/ai/generate-course",
        headers=headers,
        json={
            "topic": "Алгоритмдер",
            "difficulty": "beginner",
            "language": "kk",
            "lessons_count": 3,
            "learning_goals": ["Тақырыпты түсіну"],
        },
    )
    assert ai_kk.status_code == 200, ai_kk.text
    assert len(ai_kk.json()["draft"]["lessons"]) == 3

    # Colored folder + Smart Import create with smart_cleanup + test session mode
    folder = client.post(
        "/api/v1/folders",
        headers=headers,
        json={"title": "Английский", "color_hex": "#F59E0B", "icon_name": "translate", "is_public": True},
    )
    assert folder.status_code == 201
    folder_id = folder.json()["id"]
    assert folder.json()["color_hex"] == "#F59E0B"

    imp_create = client.post(
        "/api/v1/modules/smart-import/create",
        headers=headers,
        json={
            "title": "Academic Vocabulary",
            "folder_id": folder_id,
            "raw_text": "1. to achieve — достигать\n- to assume — предполагать\n• to reduce | сокращать",
            "term_delimiter": "—",
            "smart_cleanup": True,
        },
    )
    assert imp_create.status_code == 201, imp_create.text
    mod_data = imp_create.json()
    assert mod_data["terms_count"] == 3
    assert mod_data["terms"][0]["term"] == "to achieve"
    assert mod_data["terms"][2]["term"] == "to reduce"

    # Folder now reports terms_count == 3
    folders_list = client.get("/api/v1/folders?tab=my", headers=headers)
    assert folders_list.status_code == 200
    assert folders_list.json()[0]["terms_count"] == 3

    # Quizlet 4th mode: test
    test_sess = client.post(
        f"/api/v1/modules/{mod_data['id']}/sessions",
        headers=headers,
        json={
            "mode": "test",
            "total_cards": 3,
            "learned_count": 3,
            "mastered_term_ids": [t["id"] for t in mod_data["terms"]],
            "duration_seconds": 95,
        },
    )
    assert test_sess.status_code == 200
    assert test_sess.json()["mastery"]["mastered_count"] == 3

    # Media upload with application/octet-stream MIME fallback to .png & folder='quiz_images'
    png_1x1 = (
        b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01"
        b"\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\nIDATx\x9cc\x00\x01"
        b"\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82"
    )
    media = client.post(
        "/api/v1/media/upload",
        headers=headers,
        data={"folder": "quiz_images"},
        files={"file": ("diagram.png", png_1x1, "application/octet-stream")},
    )
    assert media.status_code == 200, media.text
    assert "/local-media/quiz_images/" in media.json()["url"]


def test_ai_payload_sanitizer_handles_llm_nulls() -> None:
    from app.schemas.ai import AICourseGenerateRequest
    from app.schemas.ai import AIGeneratedCourseDraft
    from app.services.ai_generator import _sanitize_llm_course_payload

    req = AICourseGenerateRequest(topic="Python", difficulty="beginner", language="ru", lessons_count=3)
    raw_llm = {
        "title": "Python Mini",
        "description": "Короткий курс по Python",
        "category": None,
        "tags": None,
        "difficulty": "invalid_level",
        "lessons": [
            {
                "title": "Урок 1",
                "lesson_type": "unknown",
                "theory_markdown": "Текст урока",
                "image_urls": None,
                "examples": None,
                "key_terms": [{"term": "var", "definition": "переменная"}],
                "quizzes": [
                    {
                        "question": "Выберите тип",
                        "question_type": "single_choice",
                        "options": ["int", "str"],
                        "correct_option_index": None,
                        "pairs": None,
                        "explanation": None,
                    },
                    {
                        "question": "Сопоставьте",
                        "question_type": "matching",
                        "options": None,
                        "pairs": [{"left": "1", "right": "int"}, {"left": "'a'", "right": "str"}],
                        "explanation": None,
                    },
                    {
                        "question": "Объясните своими словами",
                        "question_type": "self_check",
                        "options": None,
                        "pairs": None,
                        "reference_answer": "",
                        "explanation": "Эталон из объяснения",
                    },
                ],
            }
        ],
    }
    cleaned = _sanitize_llm_course_payload(raw_llm, req)
    draft = AIGeneratedCourseDraft.model_validate(cleaned)
    assert draft.difficulty == "beginner"
    assert len(draft.lessons) == 1
    assert len(draft.lessons[0].quizzes) == 3
    assert draft.lessons[0].quizzes[0].correct_option_index == 0
    assert draft.lessons[0].quizzes[2].reference_answer == "Эталон из объяснения"
