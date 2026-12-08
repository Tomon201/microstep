from fastapi.testclient import TestClient
from tests.conftest import register_and_headers


def test_courses_lessons_v8_reviews_and_v9_continue_save_terms(client: TestClient) -> None:
    author_headers = register_and_headers(client, "author1")
    student_headers = register_and_headers(client, "student1")

    create_resp = client.post(
        "/api/v1/courses",
        headers=author_headers,
        json={
            "title": "Flutter BLoC за 5 минут",
            "description": "Короткий практический курс",
            "category": "Flutter",
            "tags": ["flutter", "bloc"],
            "difficulty": "beginner",
            "is_public": True,
            "price_coins": 30,
            "lessons": [
                {
                    "title": "Урок 1: События и Состояния",
                    "estimated_minutes": 5,
                    "theory_markdown": "# BLoC Basics\nEvents in -> States out.",
                    "reward_coins": 10,
                    "key_terms": [
                        {"term": "Event", "definition": "Входное событие для BLoC"},
                        {"term": "State", "definition": "Выходное состояние UI"},
                    ],
                    "quizzes": [
                        {
                            "question": "Что принимает BLoC на вход?",
                            "question_type": "single_choice",
                            "options": ["Events", "Widgets"],
                            "correct_option_index": 0,
                        }
                    ],
                },
                {
                    "title": "Урок 2: BlocBuilder",
                    "estimated_minutes": 5,
                    "theory_markdown": "# BlocBuilder\nRebuilds UI.",
                    "reward_coins": 10,
                    "quizzes": [
                        {
                            "question": "Сколько минут длится урок?",
                            "question_type": "text_input",
                            "correct_text": "5",
                        }
                    ],
                },
            ],
        },
    )
    assert create_resp.status_code == 201, create_resp.text
    course = create_resp.json()
    course_id = course["id"]
    lesson_1_id = course["lessons"][0]["id"]
    lesson_2_id = course["lessons"][1]["id"]

    # Paid lesson blocked until enrolled
    blocked = client.get(f"/api/v1/courses/{course_id}/lessons/{lesson_1_id}", headers=student_headers)
    assert blocked.status_code == 402

    # Enroll in paid course
    enroll = client.post(f"/api/v1/courses/{course_id}/enroll", headers=student_headers)
    assert enroll.status_code == 200

    # Complete lesson 1 with 1 mistake -> awards XP, coins, streak bonus, records mistake for v9 workout
    complete = client.post(
        f"/api/v1/courses/{course_id}/lessons/{lesson_1_id}/complete",
        headers=student_headers,
        json={
            "score": 0,
            "max_score": 1,
            "time_spent_seconds": 300,
            "mistakes": [
                {
                    "prompt": "Что принимает BLoC на вход?",
                    "correct_answer": "Events",
                    "user_answer": "Widgets",
                    "options": ["Events", "Widgets"],
                }
            ],
        },
    )
    assert complete.status_code == 200
    comp_data = complete.json()
    assert comp_data["xp_awarded"] == 25
    assert comp_data["new_xp_total"] == 25
    assert comp_data["level"] == 1
    assert comp_data["mistakes_recorded"] == 1
    assert comp_data["available_key_terms_count"] == 2
    assert comp_data["course_progress_percent"] == 50.0

    # v9 Stepik x Quizlet: Save terms from lesson 1 directly into a new Quizlet flashcard module
    saved_mod = client.post(
        f"/api/v1/courses/{course_id}/lessons/{lesson_1_id}/save-terms-to-module",
        headers=student_headers,
        json={},
    )
    assert saved_mod.status_code == 201
    assert saved_mod.json()["terms_count"] == 2
    assert saved_mod.json()["mastery"]["new_count"] == 2

    # v9 Home Feed returns pinned "Continue" card pointing to lesson 2 + pending_mistakes_count == 1
    feed = client.get("/api/v1/courses", headers=student_headers)
    assert feed.status_code == 200
    feed_json = feed.json()
    assert feed_json["pending_mistakes_count"] == 1
    assert feed_json["continue_item"]["item_type"] == "course"
    assert feed_json["continue_item"]["id"] == course_id
    assert feed_json["continue_item"]["next_lesson_id"] == lesson_2_id

    # v8 Reviews contract
    rev1 = client.post(
        f"/api/v1/courses/{course_id}/reviews",
        headers=student_headers,
        json={"rating": 5, "comment": "Топ курс по 5 минут в день!"},
    )
    assert rev1.status_code == 201
    assert rev1.json()["average_rating"] == 5.0
    assert rev1.json()["reviews_count"] == 1

    # v9 Profile dashboard shows XP level_info & GitHub heatmap intensity > 0
    prof = client.get("/api/v1/profile/me", headers=student_headers)
    assert prof.status_code == 200
    prof_json = prof.json()
    assert prof_json["level_info"]["xp_total"] == 25
    assert prof_json["pending_mistakes_count"] == 1
    assert len(prof_json["heatmap"]) == 1
    assert prof_json["heatmap"][0]["intensity_level"] >= 1
