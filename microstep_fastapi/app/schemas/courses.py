from datetime import datetime
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field, model_validator


QuizQuestionType = Literal["single_choice", "multiple_choice", "text_input", "true_false"]


class QuizQuestionSchema(BaseModel):
    question: str = Field(min_length=2, max_length=1000)
    question_type: QuizQuestionType = "single_choice"
    options: list[str] = Field(default_factory=list)
    correct_option_index: int | None = None
    correct_option_indices: list[int] = Field(default_factory=list)
    correct_text: str | None = None
    explanation: str = ""

    @model_validator(mode="after")
    def validate_question_payload(self) -> "QuizQuestionSchema":
        if self.question_type == "single_choice":
            if len(self.options) < 2:
                raise ValueError("single_choice requires at least 2 options.")
            if self.correct_option_index is None or not (0 <= self.correct_option_index < len(self.options)):
                raise ValueError("correct_option_index must point to a valid option.")
        elif self.question_type == "true_false":
            if not self.options:
                self.options = ["Верно", "Неверно"]
            if self.correct_option_index is None or not (0 <= self.correct_option_index < len(self.options)):
                raise ValueError("true_false requires valid correct_option_index (0 or 1).")
        elif self.question_type == "multiple_choice":
            if len(self.options) < 2 or not self.correct_option_indices:
                raise ValueError("multiple_choice requires options and correct_option_indices.")
        elif self.question_type == "text_input":
            if not self.correct_text or not self.correct_text.strip():
                raise ValueError("text_input requires non-empty correct_text.")
        return self


class LessonKeyTermSchema(BaseModel):
    """v9 Stepik x Quizlet bridge: key terms inside a lesson ready to export into flashcards."""

    term: str = Field(min_length=1, max_length=500)
    definition: str = Field(min_length=1, max_length=2000)


class LessonCreateRequest(BaseModel):
    title: str = Field(min_length=2, max_length=200)
    order_index: int | None = Field(default=None, ge=1)
    estimated_minutes: int = Field(default=5, ge=1, le=30)
    theory_markdown: str = Field(min_length=1)
    image_urls: list[str] = Field(default_factory=list)
    quizzes: list[QuizQuestionSchema] = Field(default_factory=list)
    key_terms: list[LessonKeyTermSchema] = Field(default_factory=list)
    reward_coins: int = Field(default=10, ge=0, le=100)


class LessonUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=200)
    order_index: int | None = Field(default=None, ge=1)
    estimated_minutes: int | None = Field(default=None, ge=1, le=30)
    theory_markdown: str | None = None
    image_urls: list[str] | None = None
    quizzes: list[QuizQuestionSchema] | None = None
    key_terms: list[LessonKeyTermSchema] | None = None
    reward_coins: int | None = Field(default=None, ge=0, le=100)


class LessonResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    course_id: str
    order_index: int
    title: str
    estimated_minutes: int
    theory_markdown: str
    image_urls: list[str]
    quizzes: list[QuizQuestionSchema]
    key_terms: list[LessonKeyTermSchema] = Field(default_factory=list)
    reward_coins: int
    is_completed: bool = False
    created_at: datetime


class LessonSummaryItem(BaseModel):
    id: str
    order_index: int
    title: str
    estimated_minutes: int
    reward_coins: int
    quizzes_count: int
    key_terms_count: int = 0
    is_completed: bool = False


class CourseCreateRequest(BaseModel):
    title: str = Field(min_length=2, max_length=200)
    description: str = Field(default="", max_length=4000)
    cover_url: str | None = Field(default=None, max_length=512)
    category: str = Field(default="General", max_length=80)
    tags: list[str] = Field(default_factory=list)
    difficulty: Literal["beginner", "intermediate", "advanced"] = "beginner"
    is_public: bool = True
    price_coins: int = Field(default=0, ge=0, le=10000)
    is_ai_generated: bool = False
    lessons: list[LessonCreateRequest] = Field(default_factory=list)


class CourseUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=200)
    description: str | None = Field(default=None, max_length=4000)
    cover_url: str | None = Field(default=None, max_length=512)
    category: str | None = Field(default=None, max_length=80)
    tags: list[str] | None = None
    difficulty: Literal["beginner", "intermediate", "advanced"] | None = None
    is_public: bool | None = None
    price_coins: int | None = Field(default=None, ge=0, le=10000)


class CourseCardResponse(BaseModel):
    id: str
    author_id: str
    author_name: str
    author_avatar_url: str | None = None
    title: str
    description: str
    cover_url: str | None = None
    category: str
    tags: list[str]
    difficulty: str
    is_public: bool
    price_coins: int
    is_ai_generated: bool
    average_rating: float
    reviews_count: int
    lessons_count: int
    is_enrolled: bool = False
    progress_percent: float = 0.0
    created_at: datetime


class ContinueLearningItem(BaseModel):
    """v9 Pinned 'Продолжить' card at the top of the Home screen."""

    item_type: Literal["course", "module"]
    id: str
    title: str
    subtitle: str
    cover_url: str | None = None
    progress_percent: float
    next_lesson_id: str | None = None


class CoursesFeedResponse(BaseModel):
    continue_item: ContinueLearningItem | None = None
    pending_mistakes_count: int = 0
    top_courses: list[CourseCardResponse]
    items: list[CourseCardResponse]
    total: int


class CourseDetailResponse(CourseCardResponse):
    lessons: list[LessonSummaryItem]


class CourseOfflineBundleResponse(CourseCardResponse):
    """Full course payload with all lesson theories, quizzes & key_terms for Hive offline caching."""

    lessons: list[LessonResponse]


class LessonMistakeInput(BaseModel):
    prompt: str = Field(min_length=1, max_length=1000)
    correct_answer: str = Field(min_length=1, max_length=1000)
    user_answer: str = Field(default="", max_length=1000)
    options: list[str] = Field(default_factory=list)
    explanation: str = Field(default="", max_length=2000)


class LessonCompleteRequest(BaseModel):
    score: int = Field(default=0, ge=0)
    max_score: int = Field(default=0, ge=0)
    time_spent_seconds: int = Field(default=300, ge=1, le=7200)
    mistakes: list[LessonMistakeInput] = Field(default_factory=list)


class LessonCompleteResponse(BaseModel):
    lesson_id: str
    course_id: str
    first_time_completed: bool
    xp_awarded: int
    new_xp_total: int
    level: int
    leveled_up: bool
    rank_code: str
    rank_title: str
    coins_awarded: int
    streak_bonus_awarded: int
    new_coins_balance: int
    current_streak: int
    course_progress_percent: float
    course_completed: bool
    mistakes_recorded: int = 0
    available_key_terms_count: int = 0


class SaveLessonTermsToModuleRequest(BaseModel):
    """v9 button: 'Сохранить термины из урока в карточки'."""

    target_module_id: str | None = None
    new_module_title: str | None = Field(default=None, max_length=200)
    folder_id: str | None = None
    is_public: bool = False
    terms: list[LessonKeyTermSchema] | None = None
