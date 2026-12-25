# API Contract (FastAPI <-> Flutter, v11)

Base prefix: `/api/v1`  
Auth header: `Authorization: Bearer <access_token>`

---

## 1. Health & Startup Migrations
- `GET /health` | `GET /api/v1/health` -> `{ "status": "ok", "service": "Microstep API", "version": "1.1.0", "env": "development" }`
- On startup (`lifespan`), `Base.metadata.create_all` runs followed by `run_safe_schema_migrations(engine)` (`ALTER TABLE ... ADD COLUMN IF NOT EXISTS` on Postgres / `ADD COLUMN` if missing on SQLite) for `users.is_guest`, `courses.is_draft`, `courses.enrolled_count`, `lessons.module_id`, `lessons.lesson_type`, `lessons.video_url`, `lessons.examples`, `folders.color_hex`, `folders.icon_name`.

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
- `POST /api/v1/auth/change-password` (Auth) — `{ "current_password": "...", "new_password": "..." }`

---

## 3. Profile, Achievements, Heatmap, Detailed Stats & Tenge Wallet (v11)
- `GET /api/v1/profile/me` (Auth) -> `ProfileDashboardResponse`:
  - `is_guest`, `level_info`, `current_streak`, `longest_streak`, `pending_mistakes_count`
  - `achievements`: 6 badges (`first_course`, `streak_7`, `courses_5`, `lessons_50`, `words_1000`, `mistakes_fixer`) with `progress`, `target`, `is_unlocked`, `unlocked_at`
  - `stats`: includes `completed_courses_count`, `average_score_percent`, `bookmarked_courses_count`, `mastered_words_count`
  - `heatmap`: GitHub/Stepik teal grid cells (`intensity_level` `0..4`)
- `GET /api/v1/profile/stats?period=week|month|year` (Auth) -> `ProfileDetailedStatsResponse`:
  - `period`, `total_minutes`, `total_lessons`, `completed_courses_count`, `mastered_words_count`, `average_score_percent`, `current_streak`, `longest_streak`, `bars[]`, `heatmap[]`
- `PATCH /api/v1/profile/me` (Auth) — `{ "display_name": "Alex", "username": "alex_new", "email": "alex@example.com", "bio": "...", "avatar_url": "https://..." }`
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
  - Lesson supports `module_id`, `lesson_type` (`theory|practice|quiz`), optional `video_url` (`http(s)` URL; lesson requires `theory_markdown` or `video_url`, summaries expose `has_video`), `examples[]` (`title`, `code`, `language`, `explanation`), `key_terms[]`, and `quizzes[]` with **3 task formats**:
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

---

## 10. Online Battles («Поля битвы») — REST, Economical AI Generation & WebSocket
Base prefix: `/api/v1/battles`  
Format: Free-for-all (`2–10` live players), no bots/power-ups/teams/chat/wagers/coin rewards/global rankings.  
Auth note: Authenticated users include both regular accounts and `/api/v1/auth/guest` accounts (`is_guest=true`) with JWT bearer tokens. All Battle error codes are machine-readable keys (no hardcoded Russian messages).

### Content Validation Rules (Pydantic v2 — chars AND words)
- Battlefield `questions`: min `3`, max `100`.
- `text`: non-empty, max `350` chars AND max `50` words.
- `options`: `2` to `4` unique non-empty strings; each max `400` chars AND max `50` words.
- `correct_index`: strict `int` in `0 .. len(options) - 1`.
- `picker_label` (optional): nullable; if non-empty, max `25` chars AND max `3` words.
- `difficulty`: `easy | medium | hard` (default `medium`).
- `answer_time_sec`: `5 | 10 | 15 | 30` (default `15`); `pick_time_sec`: `5 | 7 | 10` (default `7`); `scoring_mode`: `fixed | speed_bonus` (default `speed_bonus`); `visibility`: `public | code` (default `code`); `max_questions`: nullable (`3..100`).

### Battlefields CRUD
- `GET /api/v1/battles/battlefields?scope=public|mine` (Optional Auth; `scope=mine` requires Auth -> `401 error_unauthorized`):
  - Returns `BattlefieldSummaryResponse[]`: `id`, `owner_id`, `owner_display_name`, `is_owner`, `title`, `description`, `visibility`, `answer_time_sec`, `pick_time_sec`, `scoring_mode`, `max_questions`, `questions_count`, `created_at`, `updated_at`.
- `POST /api/v1/battles/battlefields` (Auth) -> `201 BattlefieldOwnerDetailResponse` (includes `questions[].correct_index`).
- `GET /api/v1/battles/battlefields/{id}` (Optional Auth):
  - Owner receives `BattlefieldOwnerDetailResponse` (includes `correct_index`).
  - If `visibility != "public"` and caller is not owner (or unauthenticated) -> `403 error_forbidden`.
  - Public battlefield viewed by non-owner / unauthenticated receives `BattlefieldPublicDetailResponse` (**strictly omits `correct_index`**).
  - Missing -> `404 error_battlefield_not_found`.
- `PUT /api/v1/battles/battlefields/{id}` (Auth, owner only -> `403 error_forbidden`) -> `BattlefieldOwnerDetailResponse`. Replaces metadata and (if provided) full `questions[]` list.
- `DELETE /api/v1/battles/battlefields/{id}` (Auth, owner only -> `403 error_forbidden`) -> `204`. Evicts any active rooms for that battlefield and cascades DB deletion.

### Economical AI Question Generation (1-Shot + Atomic Coin Deduction + Refund)
- Reuses existing `AI_API_KEY`, `AI_BASE_URL`, `AI_MODEL`, `AI_LOCAL_FALLBACK` and existing wallet (`users.coins_balance`, `coin_transactions`).
- Configurable env vars: `BATTLE_AI_GEN_COST` (default `20`), `BATTLE_AI_COOLDOWN_SEC` (default `8`).
- `GET /api/v1/battles/ai/config`:
  ```json
  {
    "cost": 20,
    "min_questions": 3,
    "max_questions": 10,
    "default_questions": 5,
    "min_options": 2,
    "max_options": 4,
    "default_options": 4,
    "topic_min_length": 3,
    "topic_max_length": 150,
    "description_max_length": 250,
    "cooldown_sec": 8,
    "supported_difficulties": ["mixed", "easy", "medium", "hard"],
    "supported_languages": ["ru", "kk", "en"],
    "available": true
  }
  ```
- `POST /api/v1/battles/ai/generate-questions` (Auth):
  - Request:
    ```json
    {
      "topic": "Основы SQL",
      "description": "SELECT, JOIN, индексы",
      "question_count": 5,
      "options_count": 4,
      "difficulty": "mixed",
      "language": "ru"
    }
    ```
    (`topic`: `3..150` chars, `description`: optional max `250` chars, `question_count`: `3..10` default `5`, `options_count`: `2..4` default `4`, `difficulty`: `mixed|easy|medium|hard` default `mixed`, `language`: `ru|kk|en` default `ru`).
  - Token-saving guarantees:
    1. Exactly **1 LLM HTTP call** per request (no retries, no repair/self-check loop).
    2. Compact prompt with only request fields (no history or DB context).
    3. Raw JSON array output with short keys (`text`, `options`, `correct_index`, `difficulty`, `picker_label`).
    4. Hard output cap `min(2800, question_count * 240 + 200)` tokens + `reasoning_effort: "low"` for reasoning/Gemini 2.5+ models.
    5. Checks availability -> busy -> cooldown (`~8s` per user) BEFORE atomic `UPDATE users SET coins_balance = coins_balance - cost WHERE id = ... AND coins_balance >= cost` (`tx_type="battle_ai_generation"`).
    6. Clips chars/words, deduplicates options/questions, validates with `BattleQuestionInput`; on any error, `asyncio.CancelledError`, or `< 3` (`MIN_BATTLEFIELD_QUESTIONS`) valid questions, atomically refunds coins via a fresh short DB session (`tx_type="battle_ai_refund"`) and either re-raises `CancelledError` or returns `502 error_ai_generation_failed`.
  - Response `200`:
    ```json
    {
      "questions": [
        {
          "text": "Какой оператор объединяет строки из двух таблиц?",
          "options": ["JOIN", "ORDER BY", "GROUP BY", "LIMIT"],
          "correct_index": 0,
          "picker_label": "Объединения",
          "difficulty": "easy"
        }
      ],
      "cost_charged": 20,
      "balance_after": 80
    }
    ```
  - Error codes: `400 error_insufficient_balance`, `409 error_ai_busy`, `429 error_ai_rate_limited`, `502 error_ai_generation_failed`, `503 error_ai_unavailable`.

### Battle Rooms & 40-Minute TTL
- TTL: `expires_at = created_at + 40 min`. Expired rooms are deleted from DB & RAM (lazy check on REST/WS + background `asyncio` task every `5 min`, querying only `expires_at <= now` candidates and re-checking expiry inside `room.lock`). Active `in_progress` matches get a hard grace ceiling of `expires_at + 15 min`. On server startup, all leftover `BattleRoom` (and `BattleRoomParticipant`) rows are purged because in-memory WebSockets are lost on restart; `Battlefield` and `BattlefieldQuestion` are preserved.
- `POST /api/v1/battles/rooms` (Auth) -> `201`:
  - Request: `{ "battlefield_id": "uuid", "is_public": false, "max_players": 10 }` (`max_players`: `2..10`, default `10`).
  - Response: `{ "id", "room_code": "1234", "battlefield_id", "host_id", "is_public": false, "status": "lobby", "max_players": 10, "created_at", "expires_at" }`.
  - Errors: `404 error_battlefield_not_found`, `403 error_forbidden`, `400 error_not_enough_questions`.
- `GET /api/v1/battles/rooms/public`:
  - Cleans expired rooms first; returns only live in-memory lobbies (`runtime is not None`, `phase == "lobby"`, `is_public == true`, non-expired, `1 <= participants_count < max_players`), sorted by `created_at` desc. If `host_id` is no longer active, reassigns host to an active participant.
  - Item fields: `room_code`, `battlefield_id`, `battlefield_title`, `battlefield_description`, `host_display_name`, `participants_count`, `max_players`, `answer_time_sec`, `scoring_mode`, `expires_at`.
- `GET /api/v1/battles/rooms/{room_code}`:
  - Checks existence, TTL, and joinability.
  - Errors: `404 error_room_not_found`, `410 error_room_expired`.
  - Response: `room_code`, `battlefield_id`, `battlefield_title`, `battlefield_description`, `host_id`, `host_display_name`, `is_public`, `status`, `participants_count`, `max_players`, `answer_time_sec`, `pick_time_sec`, `scoring_mode`, `expires_at`, `can_join`, `error_code` (`null | error_match_started | error_room_full`).

### WebSocket Protocol
Endpoint: `WS /api/v1/battles/ws/{room_code}`  
Authentication (required): JWT access token via header `Authorization: Bearer <access_token>` OR query parameter `?token=<access_token>` (for cross-platform Flutter compatibility). `player_id` and `display_name` are taken strictly from the authenticated `User` in DB; query-supplied `player_id` / `display_name` are ignored.  
Close codes: `4401` (`error_unauthorized`), `4000` (`error_invalid_params`), `4002` (`error_room_expired`), `4003` (`error_match_started`), `4004` (`error_room_not_found`), `4005` (`error_room_full`), `4009` (superseded by newer connection of the same user).

#### Client -> Server Commands
Accepts command name in `type` (also accepts `action` / `command`):
- Start match (host only, `>= 2` players, `lobby` phase; snapshots battlefield questions in RAM):
  `{ "type": "start_match" }`
- Submit answer (`round_question` phase; validated `0 <= answer_index < len(current_question.options)`):
  `{ "type": "submit_answer", "answer_index": 0 }`
- Pick next question (only current picker in `picking_next` phase; must be one of offered candidate IDs):
  `{ "type": "pick_question", "question_id": "uuid" }`
- Rematch (host only, `finished` phase, before `expires_at`, `>= 2` players; reshuffles RAM snapshot):
  `{ "type": "rematch" }`
- Leave room gracefully:
  `{ "type": "leave" }`

#### Server -> Client Events
Timers are synchronized via server-sent `duration_sec`.
- `lobby_state` (broadcast on join/leave/host transfer):
  ```json
  {
    "type": "lobby_state",
    "room_code": "1234",
    "battlefield_id": "uuid",
    "battlefield_title": "SQL Battle",
    "battlefield_description": "...",
    "host_id": "user-id",
    "is_public": true,
    "max_players": 10,
    "answer_time_sec": 15,
    "pick_time_sec": 7,
    "scoring_mode": "speed_bonus",
    "expires_at": "2026-12-21T13:00:00+00:00",
    "can_start": true,
    "participants": [{ "player_id": "p1", "display_name": "Alex", "joined_at": "...", "is_host": true }]
  }
  ```
- `countdown`:
  `{ "type": "countdown", "duration_sec": 3, "total_rounds": 5, "total_players": 2, "scoring_mode": "speed_bonus", "answer_time_sec": 15, "pick_time_sec": 7 }`
- `round_question` (**never includes `correct_index`**):
  ```json
  {
    "type": "round_question",
    "round_number": 1,
    "total_rounds": 5,
    "total_players": 2,
    "duration_sec": 15,
    "picked_by_player_id": null,
    "was_auto_picked": true,
    "question": { "question_id": "uuid", "text": "...", "options": ["A", "B", "C", "D"], "difficulty": "easy" }
  }
  ```
- `player_answered`:
  `{ "type": "player_answered", "round_number": 1, "player_id": "p1", "answered_count": 1, "total_players": 2 }`
- `round_result`:
  ```json
  {
    "type": "round_result",
    "round_number": 1,
    "total_rounds": 5,
    "duration_sec": 3,
    "question_id": "uuid",
    "correct_index": 0,
    "scoring_mode": "speed_bonus",
    "round_winner_id": "p1",
    "next_picker_id": "p1",
    "player_results": [{ "player_id": "p1", "display_name": "Alex", "answer_index": 0, "is_correct": true, "elapsed_ms": 1240, "points_earned": 146, "total_score": 146 }],
    "leaderboard": [{ "rank": 1, "player_id": "p1", "display_name": "Alex", "score": 146, "correct_count": 1, "total_time_ms": 1240, "is_host": true }]
  }
  ```
- `picking_next` (anti-spoiler — only picker receives up to 3 closed cards without `text`/`options`):
  ```json
  {
    "type": "picking_next",
    "next_round_number": 2,
    "total_rounds": 5,
    "picker_id": "p1",
    "picker_display_name": "Alex",
    "duration_sec": 7,
    "is_picker": true,
    "cards": [{ "question_id": "uuid", "difficulty": "medium", "picker_label": "JOINs", "card_number": 3 }]
  }
  ```
  (Non-pickers receive `"is_picker": false, "cards": []`.)
- `match_finished`:
  ```json
  {
    "type": "match_finished",
    "total_rounds": 5,
    "scoring_mode": "speed_bonus",
    "winner_ids": ["p1"],
    "leaderboard": [{ "rank": 1, "player_id": "p1", "display_name": "Alex", "score": 410, "correct_count": 3, "total_time_ms": 4200, "is_host": true }],
    "can_rematch": true,
    "expires_at": "2026-12-21T13:00:00+00:00"
  }
  ```
- `finished_state` (broadcast to remaining players when someone leaves during the `finished` phase):
  ```json
  {
    "type": "finished_state",
    "room_code": "1234",
    "host_id": "p2",
    "can_rematch": false,
    "expires_at": "2026-12-21T13:00:00+00:00",
    "left_player_id": "p1",
    "left_display_name": "Alex",
    "participants": [{ "player_id": "p2", "display_name": "Bob", "joined_at": "...", "is_host": true }]
  }
  ```
- `match_cancelled` (immediate stop & DB/RAM cleanup when any player leaves during `countdown`, `round_question`, `round_result`, or `picking_next`):
  `{ "type": "match_cancelled", "reason": "match_cancelled_player_left", "left_player_id": "p2", "left_display_name": "Bob" }`
- `error`:
  `{ "type": "error", "code": "error_unauthorized|error_room_not_found|error_room_expired|error_match_started|error_room_full|error_invalid_params|error_not_host|error_not_enough_players|error_not_enough_questions|error_invalid_phase|error_already_answered|error_invalid_answer_index|error_not_picker|error_invalid_question_pick|error_invalid_command" }`
