from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field

from app.schemas.courses import LessonMistakeInput


class OfflineLessonSyncItem(BaseModel):
    lesson_id: str
    score: int = Field(default=0, ge=0)
    max_score: int = Field(default=0, ge=0)
    time_spent_seconds: int = Field(default=300, ge=1, le=7200)
    mistakes: list[LessonMistakeInput] = Field(default_factory=list)
    completed_at: datetime | None = None


class OfflineFavoriteSyncItem(BaseModel):
    term_id: str
    is_favorite: bool


class OfflineTermStatusSyncItem(BaseModel):
    term_id: str
    status: Literal["new", "learning", "mastered"]


class OfflineQuizletSessionSyncItem(BaseModel):
    module_id: str
    mode: str = "flashcards"
    only_favorites: bool = False
    total_cards: int = Field(ge=1)
    learned_count: int = Field(ge=0)
    mistakes_count: int = Field(default=0, ge=0)
    mastered_term_ids: list[str] = Field(default_factory=list)
    learning_term_ids: list[str] = Field(default_factory=list)
    hard_term_ids: list[str] = Field(default_factory=list)
    duration_seconds: int = Field(default=120, ge=1, le=7200)


class OfflineSyncRequest(BaseModel):
    completed_lessons: list[OfflineLessonSyncItem] = Field(default_factory=list)
    favorite_toggles: list[OfflineFavoriteSyncItem] = Field(default_factory=list)
    term_status_updates: list[OfflineTermStatusSyncItem] = Field(default_factory=list)
    resolved_mistake_ids: list[str] = Field(default_factory=list)
    quizlet_sessions: list[OfflineQuizletSessionSyncItem] = Field(default_factory=list)


class OfflineSyncResponse(BaseModel):
    synced_lessons: int
    synced_favorites: int
    synced_term_statuses: int
    synced_resolved_mistakes: int
    synced_quizlet_sessions: int
    xp_awarded: int
    new_xp_total: int
    level: int
    coins_awarded: int
    new_coins_balance: int
    current_streak: int


class MediaUploadResponse(BaseModel):
    url: str
    provider: str
    folder: str


class ReminderCandidateItem(BaseModel):
    user_id: str
    username: str
    reminder_time: str
    current_streak: int
    has_fcm_token: bool


class ReminderTriggerResponse(BaseModel):
    checked_date: str
    candidates_count: int
    dispatched_count: int
    candidates: list[ReminderCandidateItem]
