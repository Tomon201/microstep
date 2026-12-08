---
trigger: always_on
---

---
trigger: glob
globs: "microstep_fastapi/**/*.py"
description: "FastAPI, Pydantic v2, Neon Postgres, and Cloudinary backend rules."
---
# FastAPI Backend Rules
- Use Pydantic v2 schemas for all requests, responses, and AI-generated course validation.
- DB: Neon Postgres via `DATABASE_URL` (`-pooler` URL) with SQLAlchemy `NullPool` (ready for Render -> Cloud Run migration).
- Media: Upload avatars/covers to Cloudinary; store only URLs in Postgres.
- Read server port from `$PORT` env variable.
- Keep AI course generation isolated in a dedicated service with structured JSON output and graceful error handling.
