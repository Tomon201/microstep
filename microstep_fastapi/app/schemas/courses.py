from datetime import datetime
from typing import Literal
from urllib.parse import urlparse
from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.schemas.profile import AchievementItem


def _validate_optional_video_url(value: str | None) -> str | None:
    if value is None or not value.strip():
        return None
    cleaned = value.strip()
    parsed = urlparse(cleaned)
    if parsed.scheme not in ("http", "https") or not parsed.netloc:
        raise ValueError("Video URL must be a valid http(s) link.")
    return cleaned


QuizQuestionType = Literal[
    "single_choice",
    "multiple_choice",
    "text_input",
    "true_false",
    "matching",
    "self_check",
]


class MatchingPairSchema(BaseModel):
    left: str = Field(min_length=1, max_length=500)
    right: str = Field(min_length=1, max_length=500)


class QuizQuestionSchema(BaseModel):
    question: str = Field(min_length=2, max_length=1000)
    question_type: QuizQuestionType = "single_choice"
    code_snippet: str | None = None
    image_url: str | None = Field(default=None, max_length=512)
    options: list[str] = Field(default_factory=list)
    correct_option_index: int | None = None
    correct_option_indices: list[int] = Field(default_factory=list)
    correct_text: str | None = None
    pairs: list[MatchingPairSchema] = Field(default_factory=list)
    reference_answer: str | None = None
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
        elif self.question_type == "matching":
            if len(self.pairs) < 2:
                raise ValueError("matching requires at least 2 pairs.")
        elif self.question_type == "self_check":
            ref = (self.reference_answer or self.correct_text or "").strip()
            if not ref:
                raise ValueError("self_check requires non-empty reference_answer.")
            self.reference_answer = ref
            self.correct_text = ref
        return self


class LessonKeyTermSchema(BaseModel):
    """v9 Stepik x Quizlet bridge: key terms inside a lesson ready to export into flashcards."""

    term: str = Field(min_length=1, max_length=500)
    definition: str = Field(min_length=1, max_length=2000)


class LessonExampleSchema(BaseModel):
    title: str = Field(default="Пример", max_length=200)
    code: str = ""
    language: str = ""
    explanation: str = ""


class LessonCreateRequest(BaseModel):
    title: str = Field(min_length=2, max_length=200)
    module_id: str | None = None
    order_index: int | None = Field(default=None, ge=1)
    lesson_type: Literal["theory", "practice", "quiz"] = "theory"
    estimated_minutes: int = Field(default=5, ge=1, le=30)
    theory_markdown: str = Field(default="")
    video_url: str | None = Field(default=None, max_length=512)
    image_urls: list[str] = Field(default_factory=list)
    examples: list[LessonExampleSchema] = Field(default_factory=list)
    quizzes: list[QuizQuestionSchema] = Field(default_factory=list)
    key_terms: list[LessonKeyTermSchema] = Field(default_factory=list)
    reward_coins: int = Field(default=10, ge=0, le=100)

    @field_validator("video_url")
    @classmethod
    def validate_video_url(cls, value: str | None) -> str | None:
        return _validate_optional_video_url(value)

    @model_validator(mode="after")
    def validate_content_or_video(self) -> "LessonCreateRequest":
        if not self.theory_markdown.strip() and not self.video_url:
            raise ValueError("Lesson requires theory_markdown or video_url.")
        return self


class LessonUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=200)
    module_id: str | None = None
    order_index: int | None = Field(default=None, ge=1)
    lesson_type: Literal["theory", "practice", "quiz"] | None = None
    estimated_minutes: int | None = Field(default=None, ge=1, le=30)
    theory_markdown: str | None = None
    video_url: str | None = Field(default=None, max_length=512)
    image_urls: list[str] | None = None
    examples: list[LessonExampleSchema] | None = None
    quizzes: list[QuizQuestionSchema] | None = None
    key_terms: list[LessonKeyTermSchema] | None = None
    reward_coins: int | None = Field(default=None, ge=0, le=100)

    @field_validator("video_url")
    @classmethod
    def validate_video_url(cls, value: str | None) -> str | None:
        return _validate_optional_video_url(value)


class LessonResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    course_id: str
    module_id: str | None = None
    order_index: int
    title: str
    lesson_type: str = "theory"
    estimated_minutes: int
    theory_markdown: str
    video_url: str | None = None
    image_urls: list[str]
    examples: list[LessonExampleSchema] = Field(default_factory=list)
    quizzes: list[QuizQuestionSchema]
    key_terms: list[LessonKeyTermSchema] = Field(default_factory=list)
    reward_coins: int
    is_completed: bool = False
    created_at: datetime


class LessonSummaryItem(BaseModel):
    id: str
    module_id: str | None = None
    order_index: int
    title: str
    lesson_type: str = "theory"
    estimated_minutes: int
    reward_coins: int
    quizzes_count: int
    key_terms_count: int = 0
    has_video: bool = False
    is_completed: bool = False


class CourseModuleCreateInput(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    order_index: int | None = Field(default=None, ge=1)
    lessons: list[LessonCreateRequest] = Field(default_factory=list)


class CourseModuleResponse(BaseModel):
    id: str
    course_id: str
    title: str
    order_index: int
    lessons_count: int = 0
    estimated_minutes: int = 0


class CourseStructureModuleInput(BaseModel):
    id: str | None = None
    title: str = Field(min_length=1, max_length=200)
    order_index: int = Field(ge=1)


class CourseStructureLessonOrderInput(BaseModel):
    lesson_id: str
    module_id: str | None = None
    module_temp_index: int | None = Field(default=None, ge=0)
    order_index: int = Field(ge=1)


class CourseStructureUpdateRequest(BaseModel):
    modules: list[CourseStructureModuleInput] = Field(default_factory=list)
    lesson_orders: list[CourseStructureLessonOrderInput] = Field(default_factory=list)


class BookmarkToggleResponse(BaseModel):
    course_id: str
    is_bookmarked: bool


class CourseCreateRequest(BaseModel):
    title: str = Field(min_length=2, max_length=200)
    description: str = Field(default="", max_length=4000)
    cover_url: str | None = Field(default=None, max_length=512)
    category: str = Field(default="General", max_length=80)
    tags: list[str] = Field(default_factory=list)
    difficulty: Literal["beginner", "intermediate", "advanced"] = "beginner"
    is_public: bool = True
    is_draft: bool = False
    price_coins: int = Field(default=0, ge=0, le=10000)
    is_ai_generated: bool = False
    modules: list[CourseModuleCreateInput] = Field(default_factory=list)
    lessons: list[LessonCreateRequest] = Field(default_factory=list)


class CourseUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=200)
    description: str | None = Field(default=None, max_length=4000)
    cover_url: str | None = Field(default=None, max_length=512)
    category: str | None = Field(default=None, max_length=80)
    tags: list[str] | None = None
    difficulty: Literal["beginner", "intermediate", "advanced"] | None = None
    is_public: bool | None = None
    is_draft: bool | None = None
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
    is_draft: bool = False
    price_coins: int
    is_ai_generated: bool
    average_rating: float
    reviews_count: int
    lessons_count: int
    enrolled_count: int = 0
    is_enrolled: bool = False
    is_bookmarked: bool = False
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
    modules: list[CourseModuleResponse] = Field(default_factory=list)
    lessons: list[LessonSummaryItem]


class CourseOfflineBundleResponse(CourseCardResponse):
    """Full course payload with all lesson theories, quizzes & key_terms for Hive offline caching."""

    modules: list[CourseModuleResponse] = Field(default_factory=list)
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
    accuracy_percent: float = 100.0
    streak_updated_today: bool = False
    unlocked_achievements: list[AchievementItem] = Field(default_factory=list)
    mistakes_recorded: int = 0
    available_key_terms_count: int = 0


class SaveLessonTermsToModuleRequest(BaseModel):
    """v9 button: 'Сохранить термины из урока в карточки'."""

    target_module_id: str | None = None
    new_module_title: str | None = Field(default=None, max_length=200)
    folder_id: str | None = None
    is_public: bool = False
    terms: list[LessonKeyTermSchema] | None = None
