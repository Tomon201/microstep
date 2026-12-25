import os
from pathlib import Path
import secrets
from dotenv import load_dotenv
from pydantic import BaseModel

BASE_DIR = Path(__file__).resolve().parent.parent.parent
load_dotenv(BASE_DIR / ".env")


def _env_bool(key: str, default: bool) -> bool:
    val = os.getenv(key)
    if val is None:
        return default
    return val.strip().lower() in {"1", "true", "yes", "on"}


class Settings(BaseModel):
    app_name: str = "Microstep API"
    app_version: str = "1.1.0"
    app_env: str = os.getenv("APP_ENV", "development")
    port: int = int(os.getenv("PORT", "8000"))
    cors_origins: str = os.getenv("CORS_ORIGINS", "*")

    # Database: defaults locally to SQLite; switch to Neon Postgres -pooler URL via env
    database_url: str = os.getenv("DATABASE_URL", f"sqlite:///{(BASE_DIR / 'microstep_local.db').as_posix()}")

    # JWT Security (ephemeral random fallback in local dev if env var is unset)
    jwt_secret_key: str = os.getenv("JWT_SECRET_KEY") or secrets.token_urlsafe(32)
    jwt_algorithm: str = os.getenv("JWT_ALGORITHM", "HS256")
    access_token_expire_minutes: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))
    refresh_token_expire_days: int = int(os.getenv("REFRESH_TOKEN_EXPIRE_DAYS", "30"))

    # Gamification, XP (v9) & Economy
    welcome_bonus_coins: int = int(os.getenv("WELCOME_BONUS_COINS", "100"))
    lesson_completion_reward_coins: int = int(os.getenv("LESSON_COMPLETION_REWARD_COINS", "10"))
    daily_streak_bonus_coins: int = int(os.getenv("DAILY_STREAK_BONUS_COINS", "15"))
    ai_course_generation_cost_coins: int = int(os.getenv("AI_COURSE_GENERATION_COST_COINS", "50"))
    battle_ai_gen_cost: int = int(os.getenv("BATTLE_AI_GEN_COST", "20"))
    battle_ai_cooldown_sec: int = int(os.getenv("BATTLE_AI_COOLDOWN_SEC", "8"))
    lesson_completion_xp: int = int(os.getenv("LESSON_COMPLETION_XP", "25"))
    quizlet_session_xp: int = int(os.getenv("QUIZLET_SESSION_XP", "15"))
    mistakes_workout_xp: int = int(os.getenv("MISTAKES_WORKOUT_XP", "20"))

    # Cloudinary
    cloudinary_cloud_name: str = os.getenv("CLOUDINARY_CLOUD_NAME", "")
    cloudinary_api_key: str = os.getenv("CLOUDINARY_API_KEY", "")
    cloudinary_api_secret: str = os.getenv("CLOUDINARY_API_SECRET", "")
    local_uploads_dir: Path = BASE_DIR / "local_uploads"

    # AI Service
    ai_api_key: str = os.getenv("AI_API_KEY", "")
    ai_base_url: str = os.getenv("AI_BASE_URL", "https://api.openai.com/v1")
    ai_model: str = os.getenv("AI_MODEL", "gpt-4o-mini")
    ai_local_fallback: bool = _env_bool("AI_LOCAL_FALLBACK", True)

    # Cloud Scheduler Push Trigger
    scheduler_secret: str = os.getenv("SCHEDULER_SECRET", "")

    # Optional local demo seed on startup (keep false in cloud / Neon Postgres)
    seed_demo_data: bool = _env_bool("SEED_DEMO_DATA", False)

    @property
    def is_cloudinary_configured(self) -> bool:
        return bool(self.cloudinary_cloud_name and self.cloudinary_api_key and self.cloudinary_api_secret)

    @property
    def cors_origin_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


settings = Settings()
