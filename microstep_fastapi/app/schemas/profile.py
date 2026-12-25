from datetime import date, datetime
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field, field_validator


class ProfileUpdateRequest(BaseModel):
    display_name: str | None = Field(default=None, min_length=1, max_length=100)
    username: str | None = Field(
        default=None,
        min_length=3,
        max_length=64,
        pattern=r"^[a-zA-Z0-9_.-]+$",
    )
    email: str | None = Field(default=None, max_length=255)
    bio: str | None = Field(default=None, max_length=1000)
    avatar_url: str | None = Field(default=None, max_length=512)

    @field_validator("display_name")
    @classmethod
    def validate_display_name(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Display name cannot be empty.")
        return cleaned

    @field_validator("username")
    @classmethod
    def validate_username(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return value.strip().lower()

    @field_validator("email")
    @classmethod
    def validate_optional_email(cls, value: str | None) -> str | None:
        if value is None or not value.strip():
            return None
        cleaned = value.strip().lower()
        if "@" not in cleaned or "." not in cleaned.split("@")[-1]:
            raise ValueError("Invalid email address format.")
        return cleaned


class UserSettingsUpdateRequest(BaseModel):
    preferred_lang: Literal["ru", "kk", "en"] | None = None
    reminder_enabled: bool | None = None
    reminder_time: str | None = Field(default=None, pattern=r"^([01]\d|2[0-3]):[0-5]\d$")
    fcm_token: str | None = Field(default=None, max_length=512)


class AchievementItem(BaseModel):
    code: str
    title: str
    description: str
    icon: str
    progress: int
    target: int
    is_unlocked: bool
    unlocked_at: datetime | None = None


class LevelProgressInfo(BaseModel):
    xp_total: int
    level: int
    current_level_xp: int
    next_level_xp: int
    level_progress_percent: float
    rank_code: str
    rank_title: str


class HeatmapDayItem(BaseModel):
    """GitHub-style teal activity heatmap cell (intensity_level 0..4)."""

    study_date: date
    lessons_completed: int
    cards_reviewed: int
    mistakes_fixed: int = 0
    minutes_spent: int
    xp_earned: int = 0
    coins_earned: int
    activity_units: int
    intensity_level: int = Field(ge=0, le=4)


class ProfileStatsSummary(BaseModel):
    total_study_days: int
    total_lessons_completed: int
    total_cards_reviewed: int
    total_mistakes_fixed: int
    total_minutes_spent: int
    created_courses_count: int
    enrolled_courses_count: int
    completed_courses_count: int = 0
    average_score_percent: float = 0.0
    bookmarked_courses_count: int = 0
    mastered_words_count: int = 0
    created_folders_count: int
    created_modules_count: int


class ProfileCourseItem(BaseModel):
    id: str
    title: str
    cover_url: str | None = None
    average_rating: float
    reviews_count: int
    lessons_count: int
    price_coins: int
    is_public: bool
    is_ai_generated: bool
    progress_percent: float = 0.0


class ProfileDashboardResponse(BaseModel):
    id: str
    username: str
    display_name: str
    email: str | None = None
    bio: str
    avatar_url: str | None = None
    is_guest: bool = False
    coins_balance: int
    level_info: LevelProgressInfo
    current_streak: int
    longest_streak: int
    last_study_date: date | None = None
    pending_mistakes_count: int = 0
    preferred_lang: str
    reminder_enabled: bool
    reminder_time: str
    stats: ProfileStatsSummary
    achievements: list[AchievementItem] = Field(default_factory=list)
    heatmap: list[HeatmapDayItem]
    created_courses: list[ProfileCourseItem]
    enrolled_courses: list[ProfileCourseItem]


class StatsBarItem(BaseModel):
    label: str
    date_key: str
    minutes_spent: int = 0
    lessons_completed: int = 0
    cards_reviewed: int = 0
    xp_earned: int = 0


class ProfileDetailedStatsResponse(BaseModel):
    period: Literal["week", "month", "year"]
    total_minutes: int
    total_lessons: int
    completed_courses_count: int
    mastered_words_count: int
    average_score_percent: float
    current_streak: int
    longest_streak: int
    bars: list[StatsBarItem]
    heatmap: list[HeatmapDayItem]


class SimulatedPurchaseRequest(BaseModel):
    pack_id: Literal[
        "small_100",
        "medium_300",
        "large_1000",
        "pack_100",
        "pack_300",
        "pack_600",
        "pack_1200",
        "pack_2500",
        "custom",
    ] = "pack_100"
    custom_amount: int | None = Field(default=None, ge=10, le=5000)


class CoinPackInfo(BaseModel):
    pack_id: str
    coins: int
    price_kzt: int
    subtitle: str
    bonus_badge: str | None = None
    is_popular: bool = False


class CoinTransactionResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    amount: int
    tx_type: str
    description: str
    created_at: datetime


class WalletResponse(BaseModel):
    coins_balance: int
    added_coins: int = 0
    ai_course_cost_coins: int
    disclaimer: str = "Цены условные. Это внутренняя валюта, реальные деньги не списываются."
    packs: list[CoinPackInfo] = Field(default_factory=list)
    recent_transactions: list[CoinTransactionResponse]
