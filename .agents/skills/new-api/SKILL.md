---
name: new-api
description: Scaffold a new FastAPI endpoint with Pydantic v2 schemas, SQLAlchemy model/query, and a concise pytest test.
---
# Create New FastAPI Endpoint

When invoked with a resource name (e.g., `/new-api reviews`):

1. Add/update SQLAlchemy model in `microstep_fastapi/app/models/` (compatible with Neon Postgres).
2. Add Pydantic v2 request/response schemas in `microstep_fastapi/app/schemas/<name>.py`.
3. Add FastAPI router in `microstep_fastapi/app/routers/<name>.py` and register it in `main.py`.
4. Add a concise test in `microstep_fastapi/tests/test_<name>.py`.
5. Run `cd microstep_fastapi && pytest -q tests/test_<name>.py` and ensure it passes.
