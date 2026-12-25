from contextlib import asynccontextmanager
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import uvicorn

from app.core.config import settings
from app.core.database import Base, engine
from app.core.migrations import run_safe_schema_migrations
import app.models  # noqa: F401 - register all SQLAlchemy models
from app.routers import ai, auth, battles, courses, media_and_sync, mistakes, profile, quizlet, reviews
from app.seed import seed_demo_data
from app.services.battle_manager import battle_manager


@asynccontextmanager
async def lifespan(app_instance: FastAPI):
    Base.metadata.create_all(bind=engine)
    run_safe_schema_migrations(engine)
    if settings.seed_demo_data:
        seed_demo_data()
    settings.local_uploads_dir.mkdir(parents=True, exist_ok=True)
    await battle_manager.on_startup(app_instance)
    try:
        yield
    finally:
        await battle_manager.on_shutdown()


app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description=(
        "MicroStep Backend API v11 (Stepik x Quizlet): 5-minute micro-courses & modules, "
        "pinned Continue card, GitHub/Stepik teal heatmap, XP levels, ranks & achievements, "
        "course ratings, reviews & bookmarks, 3 lesson task types (quiz, matching, self-check), "
        "AI course + key-terms generation (RU/KK/EN), 3-color Quizlet word mastery + 4 study modes, "
        "Save Lesson Terms to Flashcards, 2-minute Mistakes Workout, smart delimiter import, "
        "Cloudinary media uploads, and Hive offline sync."
    ),
    lifespan=lifespan,
)

allow_all_origins = settings.cors_origin_list == ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=not allow_all_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)

settings.local_uploads_dir.mkdir(parents=True, exist_ok=True)
app.mount("/local-media", StaticFiles(directory=str(settings.local_uploads_dir)), name="local-media")

API_V1_PREFIX = "/api/v1"
app.include_router(auth.router, prefix=API_V1_PREFIX)
app.include_router(profile.router, prefix=API_V1_PREFIX)
app.include_router(courses.router, prefix=API_V1_PREFIX)
app.include_router(reviews.router, prefix=API_V1_PREFIX)
app.include_router(quizlet.router, prefix=API_V1_PREFIX)
app.include_router(mistakes.router, prefix=API_V1_PREFIX)
app.include_router(ai.router, prefix=API_V1_PREFIX)
app.include_router(media_and_sync.router, prefix=API_V1_PREFIX)
app.include_router(battles.router, prefix=API_V1_PREFIX)


@app.get("/health", tags=["Health"])
@app.get("/api/v1/health", tags=["Health"])
def healthcheck() -> dict[str, str]:
    return {
        "status": "ok",
        "service": settings.app_name,
        "version": settings.app_version,
        "env": settings.app_env,
    }


if __name__ == "__main__":
    port = int(os.getenv("PORT", str(settings.port)))
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=settings.app_env == "development")
