# API Contract (FastAPI <-> Flutter, v9)

Base prefix: `/api/v1`  
Auth header: `Authorization: Bearer <access_token>`

---

## 1. Health
### `GET /health` | `GET /api/v1/health`
Response `200`: `{ "status": "ok", "service": "Microstep API", "version": "0.9.0", "env": "development" }`

---

## 2. Auth
- `POST /api/v1/auth/register` — `{ "username": "alex", "password": "secret123", "display_name": "Alex", "email": null }` -> `201 AuthTokensResponse` (`access_token`, `refresh_token`, `user` with `xp_total`, `coins_balance`, `last_active_type`, `last_active_id`)
- `POST /api/v1/auth/login` — `{ "username": "alex", "password": "secret123" }` -> `AuthTokensResponse`
- `POST /api/v1/auth/refresh` — `{ "refresh_token": "..." }` -> `AuthTokensResponse`
- `GET /api/v1/auth/me` (Auth) -> `UserSummaryResponse`
- `POST /api/v1/auth/bind-email` (Auth) — `{ "email": "alex@example.com" }`
- `POST /api/v1/auth/forgot-password` — `{ "email": "alex@example.com" }`
- `POST /api/v1/auth/reset-password` — `{ "reset_token": "...", "new_password": "..." }`

---

## 3. Profile, XP / Ranks, GitHub Heatmap & Simulated Currency (v9)
### `GET /api/v1/profile/me` (Auth)
Returns:
- `level_info`: `{ "xp_total": 125, "level": 2, "current_level_xp": 25, "next_level_xp": 150, "level_progress_percent": 16.7, "rank_code": "explorer", "rank_title": "Исследователь" }`
- `heatmap`: GitHub-style activity grid cells `{ "study_date": "2026-12-08", "lessons_completed": 2, "cards_reviewed": 10, "mistakes_fixed": 3, "minutes_spent": 14, "xp_earned": 65, "coins_earned": 35, "activity_units": 5, "intensity_level": 3 }` (`intensity_level` in `0..4` for Deep Teal `#0D9488` shading)
- `current_streak`, `longest_streak`, `pending_mistakes_count`, `stats`, `created_courses`, `enrolled_courses`, `coins_balance`
### `PATCH /api/v1/profile/me` (Auth) — `{ "display_name": "Alex", "bio": "...", "avatar_url": "https://..." }`
### `PATCH /api/v1/profile/settings` (Auth) — `{ "preferred_lang": "ru", "reminder_enabled": true, "reminder_time": "20:00", "fcm_token": "..." }`
### `GET /api/v1/wallet` (Auth)
### `POST /api/v1/wallet/purchase-simulated` (Auth) — `{ "pack_id": "small_100" | "medium_300" | "large_1000" | "custom", "custom_amount": 250 }`

---

## 4. Home Feed ("Continue" Card), Courses & 5-Minute Lessons (v9)
### `GET /api/v1/courses`
Query: `q`, `category`, `difficulty`, `sort=newest|top|free`, `mine_only=false`, `limit=20`, `offset=0`  
Response `200`:
```json
{
  "continue_item": {
    "item_type": "course",
    "id": "uuid",
    "title": "Flutter BLoC за 5 минут",
    "subtitle": "Урок: Урок 2: BlocBuilder",
    "cover_url": null,
    "progress_percent": 50.0,
    "next_lesson_id": "uuid"
  },
  "pending_mistakes_count": 2,
  "top_courses": [],
  "items": [],
  "total": 1
}
```
- `POST /api/v1/courses` (Auth) — create course + inline lessons (each lesson supports `quizzes` and `key_terms: [{"term": "...", "definition": "..."}]`).
- `GET /api/v1/courses/{course_id}` -> `CourseDetailResponse`
- `PATCH /api/v1/courses/{course_id}` (Auth) | `DELETE /api/v1/courses/{course_id}` (Auth)
- `POST /api/v1/courses/{course_id}/enroll` (Auth)
- `POST /api/v1/courses/{course_id}/lessons` (Auth)
- `GET /api/v1/courses/{course_id}/lessons/{lesson_id}`
- `PATCH /api/v1/courses/{course_id}/lessons/{lesson_id}` (Auth) | `DELETE /api/v1/courses/{course_id}/lessons/{lesson_id}` (Auth)
- `GET /api/v1/courses/{course_id}/offline-bundle` — full course + lessons + quizzes + `key_terms` for Hive offline cache.

### `POST /api/v1/courses/{course_id}/lessons/{lesson_id}/complete` (Auth)
Body:
```json
{
  "score": 1,
  "max_score": 2,
  "time_spent_seconds": 280,
  "mistakes": [
    {
      "prompt": "Что принимает BLoC на вход?",
      "correct_answer": "Events",
      "user_answer": "Widgets",
      "options": ["Events", "Widgets"],
      "explanation": "BLoC преобразует Events в States."
    }
  ]
}
```
Response `200`: includes `xp_awarded`, `new_xp_total`, `level`, `leveled_up`, `rank_code`, `rank_title`, `coins_awarded`, `streak_bonus_awarded`, `course_progress_percent`, `mistakes_recorded`, `available_key_terms_count`.

### `POST /api/v1/courses/{course_id}/lessons/{lesson_id}/save-terms-to-module` (Auth, v9 Stepik x Quizlet)
Exports `lesson.key_terms` (or custom `terms`) into an existing or brand-new Quizlet module:
Body: `{ "target_module_id": null, "new_module_title": "Термины урока 1", "folder_id": null, "is_public": false, "terms": null }` -> `201 ModuleDetailResponse`

---

## 5. Reviews (v8/v9)
### `GET /api/v1/courses/{course_id}/reviews`
Response `200`:
```json
{
  "average_rating": 4.8,
  "reviews_count": 12,
  "items": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "user_name": "Alex",
      "avatar_url": "https://res.cloudinary.com/...",
      "rating": 5,
      "comment": "Топ курс по 5 минут в день!",
      "created_at": "2026-12-08T12:00:00Z"
    }
  ]
}
```
### `POST /api/v1/courses/{course_id}/reviews` (Auth: Bearer JWT)
Body: `{ "rating": 5, "comment": "Отлично объяснено" }`  
Response `201`: `{ "id": "uuid", "average_rating": 4.85, "reviews_count": 13 }`
### `PUT /api/v1/courses/{course_id}/reviews/me` (Auth) | `DELETE /api/v1/courses/{course_id}/reviews/me` (Auth)

---

## 6. AI Course + Key Terms Generation (v9)
- `GET /api/v1/ai/config`
- `POST /api/v1/ai/generate-course` (Auth) — generates 5-lesson micro-course where every lesson includes Markdown theory, 2 quizzes, and `key_terms` ready to export into Quizlet flashcards!
- `POST /api/v1/ai/generate-course-from-file` (Auth, `multipart/form-data` with optional `.txt`/`.md`/`.csv` notes file).

---

## 7. Quizlet Folders, Modules, 3-Color Mastery & Smart Word Import (v9)
- Folders: `GET /api/v1/folders?tab=public|my&q=...`, `POST /api/v1/folders`, `GET /api/v1/folders/{id}`, `PATCH`, `DELETE`, `POST .../save`, `DELETE .../save`.
- Modules: `GET /api/v1/modules`, `POST /api/v1/modules`, `GET /api/v1/modules/{module_id}?only_favorites=false&shuffle=false`.
  - Every module includes 3-color mastery breakdown:
    `"mastery": { "new_count": 5, "learning_count": 3, "mastered_count": 2, "mastered_percent": 20.0 }`
  - Every term includes `"mastery_status": "new" | "learning" | "mastered"` and `"is_favorite": bool`.
- Term Status & Favorites:
  - `PATCH /api/v1/modules/{module_id}/terms/{term_id}/status` (Auth) — `{ "status": "new" | "learning" | "mastered" }`
  - `POST /api/v1/modules/{module_id}/terms/{term_id}/favorite` (Auth)
- Smart Import (`[niko]` or custom delimiter, text paste or `.txt`/`.csv` upload):
  - `POST /api/v1/modules/smart-import/preview` | `POST /api/v1/modules/smart-import/preview-file`
  - `POST /api/v1/modules/{module_id}/smart-import` | `POST /api/v1/modules/{module_id}/smart-import-file`
- Study Sessions (`flashcards` | `learn` | `match`):
  - `POST /api/v1/modules/{module_id}/sessions` (Auth) — updates `mastered_term_ids`, `learning_term_ids`, records `hard_term_ids` into «Работа над ошибками», awards XP, and returns updated `mastery` + `hard_terms`.

---

## 8. Mistakes Workout — «Работа над ошибками» (v9 Stepik x Quizlet)
### `GET /api/v1/mistakes?limit=15` (Auth)
Returns 2-minute workout queue of recent unresolved mistakes from both lesson quizzes (`lesson_quiz`) and flashcards (`flashcard`):
`{ "total_unresolved": 3, "estimated_minutes": 2, "items": [...] }`
### `POST /api/v1/mistakes/complete-session` (Auth)
Body: `{ "resolved_mistake_ids": ["uuid1"], "still_wrong_mistake_ids": ["uuid2"], "duration_seconds": 110 }`  
Marks fixed mistakes as resolved (and promotes fixed flashcard terms to `mastered`), awards XP, updates GitHub heatmap & streak!

---

## 9. Media (Cloudinary), Hive Offline Sync & Push Reminders
- `POST /api/v1/media/upload` (Auth, `multipart/form-data`)
- `POST /api/v1/sync/offline` (Auth) — batch-syncs Hive `completed_lessons` (with mistakes & XP), `favorite_toggles`, `term_status_updates`, `resolved_mistake_ids`, and `quizlet_sessions`.
- `POST /api/v1/notifications/trigger-reminders` (`X-Scheduler-Secret` header).
