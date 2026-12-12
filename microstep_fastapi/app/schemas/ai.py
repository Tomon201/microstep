from typing import Literal
from pydantic import BaseModel, Field

from app.schemas.courses import LessonCreateRequest


class AICourseGenerateRequest(BaseModel):
    topic: str = Field(min_length=2, max_length=300)
    difficulty: Literal["beginner", "intermediate", "advanced"] = "beginner"
    language: Literal["ru", "kk", "en"] = "ru"
    lessons_count: int = Field(default=5, ge=3, le=10)
    learning_goals: list[str] = Field(default_factory=list)
    extra_prompt: str = Field(default="", max_length=3000)
    source_notes: str = Field(default="", max_length=15000)
    save_immediately: bool = False
    is_public: bool = False


class AIGeneratedCourseDraft(BaseModel):
    """Strict Pydantic v2 contract for validating LLM structured JSON output."""

    title: str = Field(min_length=2, max_length=200)
    description: str = Field(min_length=5, max_length=4000)
    category: str = Field(default="AI Course", max_length=80)
    tags: list[str] = Field(default_factory=list)
    difficulty: Literal["beginner", "intermediate", "advanced"] = "beginner"
    lessons: list[LessonCreateRequest] = Field(min_length=1, max_length=10)


class AICourseGenerateResponse(BaseModel):
    draft: AIGeneratedCourseDraft
    saved_course_id: str | None = None
    coins_charged: int
    remaining_coins_balance: int
    generation_steps: list[str]
    used_fallback: bool = False
