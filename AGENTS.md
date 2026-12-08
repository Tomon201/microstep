# Project Context: Microlearning App (Microstep — Stepik x Quizlet)

- **Stack:** Flutter (Android/iOS/Web/Desktop, `flutter_bloc`, Hive, `l10n`) + FastAPI (Python, Pydantic v2, SQLAlchemy) + Neon Postgres + Cloudinary.
- **Repo Layout:**
  - `microstep_app/` — Flutter client (feature-first architecture under `lib/features/`).
  - `microstep_fastapi/` — FastAPI backend (`app/models/`, routers, tests).
  - `docs/api_contract.md` — single source of truth for REST endpoints and payloads.
  - `.agents/rules/` & `.agents/skills/` — workspace rules and workflows (`new-api`, `new-screen`).
- **MVP Scope & UX:**
  - 5-minute micro-lessons and AI-generated intro courses (optional text prompt alongside file upload).
  - Quizlet-style flashcard decks with favorited terms per module.
  - Course ratings and user reviews/comments.
  - Gamification: daily streaks with reminders + simulated in-app currency (no real payment SDK in MVP).
  - Centered user profile tab; adaptive layout for mobile, Web, and Desktop.
  - Multi-language support via `flutter gen-l10n`.
- **UI & Theme:**
  - Light and Dark themes via `ThemeData` (use `Theme.of(context)`, never hardcode colors in widgets).
  - Brand palette: Primary Deep Teal `#0D9488`, Secondary Amber `#F59E0B`, Light Background `#FAF9F6`, Surface Cards `#FFFFFF`, Primary Text `#1C1917`.
- **Infrastructure & Deployment:**
  - Initial backend hosting on Render (free tier), planned migration to Google Cloud Run for release (no Vercel).
  - Database on Neon Postgres; images stored on Cloudinary (never binary blobs in DB).
- **Token-saving rules:**
  1. Never read `build/`, `.dart_tool/`, `venv/`, `__pycache__/`, `*.g.dart`, `*.freezed.dart` unless explicitly asked.
  2. Search targeted symbols/files first; read only specific files or line ranges instead of whole directories.
  3. Keep terminal output compact and scoped (e.g., `pytest -q <test_path>`, `flutter analyze --no-pub`).
  4. Batch related edits in one pass; do not re-read already loaded `AGENTS.md`, `.agents/rules/`, or `docs/api_contract.md` unnecessarily.
  5. Be concise: code + short bullet points, no long essays.
  6. Never hardcode secrets, DB URLs, Cloudinary keys, or AI API keys in code.