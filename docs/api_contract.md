# API Contract (FastAPI <-> Flutter, v11)

Base prefix: `/api/v1`  
Auth header: `Authorization: Bearer <access_token>`

---

## 1. Health & Startup Migrations
- `GET /health` | `GET /api/v1/health` -> `{ "status": "ok", "service": "Microstep API", "version": "1.1.0", "env": "development" }`
- On startup (`lifespan`), `Base.metadata.create_all` runs followed by `run_safe_schema_migrations(engine)` (`ALTER TABLE ... ADD COLUMN IF NOT EXISTS` on Postgres / `ADD COLUMN` if missing on SQLite) for `users.is_guest`, `courses.is_draft`, `courses.enrolled_count`, `lessons.module_id`, `lessons.lesson_type`, `lessons.examples`, `folders.color_hex`, `folders.icon_name`.

---

## 2. Auth
- `POST /api/v1/auth/register` — `{ "username": "alex", "password": "secret123", "display_name": "Alex", "email": null }` -> `201 AuthTokensResponse`
- `POST /api/v1/auth/login` — `{ "username": "alex_or_email", "password": "secret123" }` (matches `username` OR `email`) -> `AuthTokensResponse`
- `POST /api/v1/auth/guest` — creates a guest account (`is_guest=true`) with starter coins -> `201 AuthTokensResponse`
- `POST /api/v1/auth/refresh` — `{ "refresh_token": "..." }` -> `AuthTokensResponse`
- `GET /api/v1/auth/me` (Auth) -> `UserSummaryResponse` (includes `is_guest`)
- `POST /api/v1/auth/bind-email` (Auth) — `{ "email": "alex@example.com", "username": null, "password": null, "display_name": null }` (also upgrades guest -> full account)
- `POST /api/v1/auth/forgot-password` — `{ "email": "alex@example.com" }`
- `POST /api/v1/auth/reset-password` — `{ "reset_token": "...", "new_password": "..." }`

---

## 3. Profile, Achievements, Heatmap, Detailed Stats & Tenge Wallet (v11)
- `GET /api/v1/profile/me` (Auth) -> `ProfileDashboardResponse`:
  - `is_guest`, `level_info`, `current_streak`, `longest_streak`, `pending_mistakes_count`
  - `achievements`: 6 badges (`first_course`, `streak_7`, `courses_5`, `lessons_50`, `words_1000`, `mistakes_fixer`) with `progress`, `target`, `is_unlocked`, `unlocked_at`
  - `stats`: includes `completed_courses_count`, `average_score_percent`, `bookmarked_courses_count`, `mastered_words_count`
  - `heatmap`: GitHub/Stepik teal grid cells (`intensity_level` `0..4`)
- `GET /api/v1/profile/stats?period=week|month|year` (Auth) -> `ProfileDetailedStatsResponse`:
  - `period`, `total_minutes`, `total_lessons`, `completed_courses_count`, `mastered_words_count`, `average_score_percent`, `current_streak`, `longest_streak`, `bars[]`, `heatmap[]`
- `PATCH /api/v1/profile/me` (Auth) — `{ "display_name": "Alex", "bio": "...", "avatar_url": "https://..." }`
- `PATCH /api/v1/profile/settings` (Auth) — `{ "preferred_lang": "ru|kk|en", "reminder_enabled": true, "reminder_time": "20:00", "fcm_token": "..." }`
- `GET /api/v1/wallet` (Auth) -> returns `coins_balance`, `packs` (`pack_100` `₸500`, `pack_300` `₸1250`, `pack_600` `₸2000` popular, `pack_1200` `₸3500`, `pack_2500` `₸6000`), `disclaimer`, `recent_transactions`
- `POST /api/v1/wallet/purchase-simulated` (Auth) — `{ "pack_id": "pack_100|pack_300|pack_600|pack_1200|pack_2500|small_100|medium_300|large_1000|custom", "custom_amount": 250 }`

---

## 4. Courses, Modules, Bookmarks & 3 Task Types (v11)
- `GET /api/v1/courses`:
  - Query: `q`, `category`, `difficulty`, `sort=newest|top|free`, `mine_only=false`, `bookmarked=false`, `limit=20`, `offset=0`
  - Hides `is_draft=true` from non-authors & `top_courses`; cards include `is_draft`, `enrolled_count`, `is_bookmarked`.
- `POST /api/v1/courses` (Auth) — supports `is_draft`, nested `modules[]` with lessons, and flat `lessons[]`.
- `GET /api/v1/courses/{course_id}` -> `CourseDetailResponse` (includes `modules[]`, `lessons[]`, `is_bookmarked`).
- `PATCH /api/v1/courses/{course_id}` (Auth) | `DELETE /api/v1/courses/{course_id}` (Auth)
- `PUT /api/v1/courses/{course_id}/structure` (Auth) — `{ "modules": [...], "lesson_orders": [...] }` for drag-and-drop module/lesson reordering.
- `POST /api/v1/courses/{course_id}/bookmark` (Auth) | `DELETE /api/v1/courses/{course_id}/bookmark` (Auth) -> `{ "course_id": "...", "is_bookmarked": true|false }`
- `POST /api/v1/courses/{course_id}/enroll` (Auth)
- `POST /api/v1/courses/{course_id}/lessons` (Auth) | `GET/PATCH/DELETE /api/v1/courses/{course_id}/lessons/{lesson_id}`
  - Lesson supports `module_id`, `lesson_type` (`theory|practice|quiz`), `examples[]` (`title`, `code`, `language`, `explanation`), `key_terms[]`, and `quizzes[]` with **3 task formats**:
    1. Quiz (`single_choice` / `multiple_choice` / `true_false`) + optional `code_snippet`, `image_url`
    2. Matching (`matching` with `pairs: [{"left": "...", "right": "..."}]`)
    3. Self-Check (`self_check` with `reference_answer` / `correct_text`)
- `GET /api/v1/courses/{course_id}/offline-bundle` — full course + `modules` + `lessons` + `examples` + `quizzes` + `key_terms` for Hive.
- `POST /api/v1/courses/{course_id}/lessons/{lesson_id}/complete` (Auth) -> includes `accuracy_percent`, `streak_updated_today`, `unlocked_achievements[]`, `xp_awarded`, `coins_awarded`, `streak_bonus_awarded`, `available_key_terms_count`.
- `POST /api/v1/courses/{course_id}/lessons/{lesson_id}/save-terms-to-module` (Auth)

---

## 5. Reviews
- `GET /api/v1/courses/{course_id}/reviews`
- `POST /api/v1/courses/{course_id}/reviews` (Auth)
- `PUT /api/v1/courses/{course_id}/reviews/me` (Auth) | `DELETE /api/v1/courses/{course_id}/reviews/me` (Auth)

---

## 6. AI Course + Key Terms Generation (v11)
- `GET /api/v1/ai/config` -> includes `supported_languages: ["ru", "kk", "en"]`, `learning_goals`, 4 `status_steps`
- `POST /api/v1/ai/generate-course` (Auth) — `{ "topic", "difficulty", "language": "ru|kk|en", "lessons_count", "learning_goals": [...], "extra_prompt", "source_notes", "save_immediately", "is_public" }`
- `POST /api/v1/ai/generate-course-from-file` (Auth, `multipart/form-data`) — generates lessons with `examples`, `key_terms`, and all 3 task types (`single_choice`, `matching`, `self_check`).

---

## 7. Quizlet Folders, Modules, 4 Modes & Smart Import (v11)
- Folders: `GET /api/v1/folders?tab=public|my&q=...`, `POST /api/v1/folders` (`color_hex`, `icon_name`), `GET /api/v1/folders/{id}`, `PATCH`, `DELETE`, `POST .../save`, `DELETE .../save`. Response includes `color_hex`, `icon_name`, `terms_count`.
- Modules: `GET /api/v1/modules`, `POST /api/v1/modules`, `GET /api/v1/modules/{module_id}?only_favorites=false&shuffle=false`
- Term Status & Favorites:
  - `PATCH /api/v1/modules/{module_id}/terms/{term_id}/status` (Auth)
  - `POST /api/v1/modules/{module_id}/terms/{term_id}/favorite` (Auth)
- Smart Import (`smart_cleanup: bool = true`, custom delimiter `[niko]` / `—` / `|`, text paste or `.txt`/`.csv`):
  - `POST /api/v1/modules/smart-import/preview` | `POST /api/v1/modules/smart-import/preview-file`
  - `POST /api/v1/modules/smart-import/create` (Auth) | `POST /api/v1/modules/smart-import/create-file` (Auth)
  - `POST /api/v1/modules/{module_id}/smart-import` (Auth) | `POST /api/v1/modules/{module_id}/smart-import-file` (Auth)
- Study Sessions (`flashcards` | `learn` | `match` | `test`):
  - `POST /api/v1/modules/{module_id}/sessions` (Auth)

---

## 8. Mistakes Workout — «Работа над ошибками»
- `GET /api/v1/mistakes?limit=15` (Auth)
- `POST /api/v1/mistakes/complete-session` (Auth)

---

## 9. Media (Cloudinary + Local Fallback), Hive Offline Sync & Push Reminders
- `POST /api/v1/media/upload` (Auth, `multipart/form-data`, `folder`: `avatars|course_covers|lesson_images|quiz_images|flashcards|general`, supports extension fallback when MIME is `application/octet-stream`)
- `POST /api/v1/sync/offline` (Auth)
- `POST /api/v1/notifications/trigger-reminders` (`X-Scheduler-Secret` header)
