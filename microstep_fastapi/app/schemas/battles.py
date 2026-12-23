from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field, StrictInt, field_validator, model_validator

QUESTION_MAX_CHARS = 350
QUESTION_MAX_WORDS = 50
OPTION_MIN_COUNT = 2
OPTION_MAX_COUNT = 4
OPTION_MAX_CHARS = 400
OPTION_MAX_WORDS = 50
PICKER_LABEL_MAX_CHARS = 25
PICKER_LABEL_MAX_WORDS = 3
MIN_BATTLEFIELD_QUESTIONS = 3
MAX_BATTLEFIELD_QUESTIONS = 100

AI_MIN_QUESTIONS = 3
AI_MAX_QUESTIONS = 10
AI_DEFAULT_QUESTIONS = 5
AI_MIN_OPTIONS = 2
AI_MAX_OPTIONS = 4
AI_DEFAULT_OPTIONS = 4
AI_TOPIC_MIN_CHARS = 3
AI_TOPIC_MAX_CHARS = 150
AI_DESCRIPTION_MAX_CHARS = 250


def count_words(value: str) -> int:
    cleaned = value.strip()
    return len(cleaned.split()) if cleaned else 0


class BattleQuestionInput(BaseModel):
    text: str
    options: list[str]
    correct_index: StrictInt
    picker_label: str | None = None
    difficulty: Literal["easy", "medium", "hard"] = "medium"

    @field_validator("text")
    @classmethod
    def validate_text(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("error_question_text_empty")
        if len(cleaned) > QUESTION_MAX_CHARS:
            raise ValueError("error_question_text_too_long")
        if count_words(cleaned) > QUESTION_MAX_WORDS:
            raise ValueError("error_question_text_too_many_words")
        return cleaned

    @field_validator("options")
    @classmethod
    def validate_options(cls, value: list[str]) -> list[str]:
        if not (OPTION_MIN_COUNT <= len(value) <= OPTION_MAX_COUNT):
            raise ValueError("error_options_count_invalid")
        cleaned_list: list[str] = []
        seen: set[str] = set()
        for raw_opt in value:
            opt = raw_opt.strip() if isinstance(raw_opt, str) else ""
            if not opt:
                raise ValueError("error_option_empty")
            if len(opt) > OPTION_MAX_CHARS:
                raise ValueError("error_option_too_long")
            if count_words(opt) > OPTION_MAX_WORDS:
                raise ValueError("error_option_too_many_words")
            if opt in seen:
                raise ValueError("error_options_not_unique")
            seen.add(opt)
            cleaned_list.append(opt)
        return cleaned_list

    @field_validator("picker_label")
    @classmethod
    def validate_picker_label(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            return None
        if len(cleaned) > PICKER_LABEL_MAX_CHARS:
            raise ValueError("error_picker_label_too_long")
        if count_words(cleaned) > PICKER_LABEL_MAX_WORDS:
            raise ValueError("error_picker_label_too_many_words")
        return cleaned

    @model_validator(mode="after")
    def validate_correct_index(self) -> "BattleQuestionInput":
        if not (0 <= self.correct_index < len(self.options)):
            raise ValueError("error_correct_index_out_of_range")
        return self


class BattlefieldCreateRequest(BaseModel):
    title: str = Field(min_length=1, max_length=150)
    description: str = Field(default="", max_length=1000)
    visibility: Literal["public", "code"] = "code"
    answer_time_sec: Literal[5, 10, 15, 30] = 15
    pick_time_sec: Literal[5, 7, 10] = 7
    scoring_mode: Literal["fixed", "speed_bonus"] = "speed_bonus"
    max_questions: int | None = Field(default=None, ge=MIN_BATTLEFIELD_QUESTIONS, le=MAX_BATTLEFIELD_QUESTIONS)
    questions: list[BattleQuestionInput] = Field(
        min_length=MIN_BATTLEFIELD_QUESTIONS,
        max_length=MAX_BATTLEFIELD_QUESTIONS,
    )

    @field_validator("title")
    @classmethod
    def strip_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("error_battlefield_title_empty")
        return cleaned

    @field_validator("description")
    @classmethod
    def strip_description(cls, value: str) -> str:
        return value.strip()


class BattlefieldUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=1, max_length=150)
    description: str | None = Field(default=None, max_length=1000)
    visibility: Literal["public", "code"] | None = None
    answer_time_sec: Literal[5, 10, 15, 30] | None = None
    pick_time_sec: Literal[5, 7, 10] | None = None
    scoring_mode: Literal["fixed", "speed_bonus"] | None = None
    max_questions: int | None = Field(default=None, ge=MIN_BATTLEFIELD_QUESTIONS, le=MAX_BATTLEFIELD_QUESTIONS)
    questions: list[BattleQuestionInput] | None = Field(
        default=None,
        min_length=MIN_BATTLEFIELD_QUESTIONS,
        max_length=MAX_BATTLEFIELD_QUESTIONS,
    )

    @field_validator("title")
    @classmethod
    def strip_optional_title(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("error_battlefield_title_empty")
        return cleaned

    @field_validator("description")
    @classmethod
    def strip_optional_description(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return value.strip()


class BattleQuestionPublicResponse(BaseModel):
    id: str
    text: str
    options: list[str]
    picker_label: str | None = None
    difficulty: Literal["easy", "medium", "hard"]
    order_index: int


class BattleQuestionOwnerResponse(BattleQuestionPublicResponse):
    correct_index: int


class BattlefieldSummaryResponse(BaseModel):
    id: str
    owner_id: str
    owner_display_name: str
    is_owner: bool
    title: str
    description: str
    visibility: Literal["public", "code"]
    answer_time_sec: int
    pick_time_sec: int
    scoring_mode: Literal["fixed", "speed_bonus"]
    max_questions: int | None = None
    questions_count: int
    created_at: datetime
    updated_at: datetime


class BattlefieldPublicDetailResponse(BattlefieldSummaryResponse):
    questions: list[BattleQuestionPublicResponse]


class BattlefieldOwnerDetailResponse(BattlefieldSummaryResponse):
    questions: list[BattleQuestionOwnerResponse]


class BattleAIConfigResponse(BaseModel):
    cost: int
    min_questions: int = AI_MIN_QUESTIONS
    max_questions: int = AI_MAX_QUESTIONS
    default_questions: int = AI_DEFAULT_QUESTIONS
    min_options: int = AI_MIN_OPTIONS
    max_options: int = AI_MAX_OPTIONS
    default_options: int = AI_DEFAULT_OPTIONS
    topic_min_length: int = AI_TOPIC_MIN_CHARS
    topic_max_length: int = AI_TOPIC_MAX_CHARS
    description_max_length: int = AI_DESCRIPTION_MAX_CHARS
    cooldown_sec: int
    supported_difficulties: list[str] = Field(default_factory=lambda: ["mixed", "easy", "medium", "hard"])
    supported_languages: list[str] = Field(default_factory=lambda: ["ru", "kk", "en"])
    available: bool


class GenerateBattleQuestionsRequest(BaseModel):
    topic: str = Field(min_length=AI_TOPIC_MIN_CHARS, max_length=AI_TOPIC_MAX_CHARS)
    description: str | None = Field(default=None, max_length=AI_DESCRIPTION_MAX_CHARS)
    question_count: int = Field(default=AI_DEFAULT_QUESTIONS, ge=AI_MIN_QUESTIONS, le=AI_MAX_QUESTIONS)
    options_count: int = Field(default=AI_DEFAULT_OPTIONS, ge=AI_MIN_OPTIONS, le=AI_MAX_OPTIONS)
    difficulty: Literal["mixed", "easy", "medium", "hard"] = "mixed"
    language: Literal["ru", "kk", "en"] = "ru"

    @field_validator("topic")
    @classmethod
    def strip_topic(cls, value: str) -> str:
        cleaned = value.strip()
        if len(cleaned) < AI_TOPIC_MIN_CHARS:
            raise ValueError("error_ai_topic_too_short")
        if len(cleaned) > AI_TOPIC_MAX_CHARS:
            raise ValueError("error_ai_topic_too_long")
        return cleaned

    @field_validator("description")
    @classmethod
    def strip_optional_desc(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        return cleaned or None


class GenerateBattleQuestionsResponse(BaseModel):
    questions: list[BattleQuestionInput]
    cost_charged: int
    balance_after: int


class BattleRoomCreateRequest(BaseModel):
    battlefield_id: str = Field(min_length=1, max_length=64)
    is_public: bool = False
    max_players: int = Field(default=10, ge=2, le=10)


class BattleRoomCreatedResponse(BaseModel):
    id: str
    room_code: str
    battlefield_id: str
    host_id: str
    is_public: bool
    status: Literal["lobby", "in_progress", "finished"]
    max_players: int
    created_at: datetime
    expires_at: datetime


class PublicBattleRoomResponse(BaseModel):
    room_code: str
    battlefield_id: str
    battlefield_title: str
    battlefield_description: str
    host_display_name: str
    participants_count: int
    max_players: int
    answer_time_sec: int
    scoring_mode: Literal["fixed", "speed_bonus"]
    expires_at: datetime


class BattleRoomCheckResponse(BaseModel):
    room_code: str
    battlefield_id: str
    battlefield_title: str
    battlefield_description: str
    host_id: str
    host_display_name: str
    is_public: bool
    status: Literal["lobby", "in_progress", "finished"]
    participants_count: int
    max_players: int
    answer_time_sec: int
    pick_time_sec: int
    scoring_mode: Literal["fixed", "speed_bonus"]
    expires_at: datetime
    can_join: bool
    error_code: str | None = None
