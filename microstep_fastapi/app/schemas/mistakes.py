from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field


class MistakeItemResponse(BaseModel):
    id: str
    source_type: Literal["lesson_quiz", "flashcard"]
    course_id: str | None = None
    lesson_id: str | None = None
    module_id: str | None = None
    term_id: str | None = None
    prompt: str
    correct_answer: str
    user_answer: str = ""
    options: list[str] = Field(default_factory=list)
    explanation: str = ""
    wrong_count: int = 1
    created_at: datetime


class MistakesWorkoutQueueResponse(BaseModel):
    total_unresolved: int
    estimated_minutes: int = 2
    items: list[MistakeItemResponse]


class MistakesSessionCompleteRequest(BaseModel):
    resolved_mistake_ids: list[str] = Field(default_factory=list)
    still_wrong_mistake_ids: list[str] = Field(default_factory=list)
    duration_seconds: int = Field(default=120, ge=1, le=3600)


class MistakesSessionCompleteResponse(BaseModel):
    resolved_count: int
    remaining_unresolved: int
    xp_awarded: int
    new_xp_total: int
    level: int
    leveled_up: bool
    rank_code: str
    rank_title: str
    streak_bonus_awarded: int
    current_streak: int
    coins_balance: int
