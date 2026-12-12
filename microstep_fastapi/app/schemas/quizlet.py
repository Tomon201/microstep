from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field


TermMasteryStatus = Literal["new", "learning", "mastered"]


class ModuleMasteryBreakdown(BaseModel):
    """v9 3-color word mastery indicator (серый Новые / янтарный В процессе / зелёный Выучено)."""

    new_count: int = 0
    learning_count: int = 0
    mastered_count: int = 0
    mastered_percent: float = 0.0


class TermCreateInput(BaseModel):
    term: str = Field(min_length=1, max_length=1000)
    definition: str = Field(min_length=1, max_length=2000)
    image_url: str | None = Field(default=None, max_length=512)


class TermUpdateInput(BaseModel):
    term: str | None = Field(default=None, min_length=1, max_length=1000)
    definition: str | None = Field(default=None, min_length=1, max_length=2000)
    image_url: str | None = Field(default=None, max_length=512)


class TermStatusUpdateRequest(BaseModel):
    status: TermMasteryStatus


class TermResponse(BaseModel):
    id: str
    module_id: str
    term: str
    definition: str
    image_url: str | None = None
    order_index: int
    is_favorite: bool = False
    mastery_status: TermMasteryStatus = "new"
    created_at: datetime


class FolderCreateRequest(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: str = Field(default="", max_length=2000)
    color_hex: str = Field(default="#0D9488", max_length=16)
    icon_name: str = Field(default="folder", max_length=32)
    is_public: bool = True


class FolderUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=1, max_length=200)
    description: str | None = Field(default=None, max_length=2000)
    color_hex: str | None = Field(default=None, max_length=16)
    icon_name: str | None = Field(default=None, max_length=32)
    is_public: bool | None = None


class ModuleSummaryResponse(BaseModel):
    id: str
    owner_id: str
    owner_name: str
    folder_id: str | None = None
    title: str
    description: str
    is_public: bool
    terms_count: int
    favorites_count: int = 0
    mastery: ModuleMasteryBreakdown = Field(default_factory=ModuleMasteryBreakdown)
    created_at: datetime


class FolderResponse(BaseModel):
    id: str
    owner_id: str
    owner_name: str
    title: str
    description: str
    color_hex: str = "#0D9488"
    icon_name: str = "folder"
    is_public: bool
    is_saved: bool = False
    modules_count: int = 0
    terms_count: int = 0
    created_at: datetime


class FolderDetailResponse(FolderResponse):
    modules: list[ModuleSummaryResponse]


class ModuleCreateRequest(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: str = Field(default="", max_length=2000)
    folder_id: str | None = None
    is_public: bool = True
    terms: list[TermCreateInput] = Field(default_factory=list)


class ModuleUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=1, max_length=200)
    description: str | None = Field(default=None, max_length=2000)
    folder_id: str | None = None
    is_public: bool | None = None


class ModuleDetailResponse(ModuleSummaryResponse):
    terms: list[TermResponse]


class SmartImportPreviewRequest(BaseModel):
    raw_text: str = Field(min_length=1)
    term_delimiter: str = Field(default="[niko]", min_length=1, max_length=32)
    card_delimiter: str = Field(default="\n", min_length=1, max_length=32)
    smart_cleanup: bool = True


class ParsedCardPreviewItem(BaseModel):
    term: str
    definition: str


class SmartImportPreviewResponse(BaseModel):
    parsed_count: int
    skipped_lines: list[str]
    cards: list[ParsedCardPreviewItem]


class SmartImportCommitRequest(SmartImportPreviewRequest):
    replace_existing: bool = False


class SmartImportCreateModuleRequest(SmartImportPreviewRequest):
    title: str = Field(min_length=1, max_length=200)
    description: str = Field(default="", max_length=2000)
    folder_id: str | None = None
    is_public: bool = False


class FavoriteToggleResponse(BaseModel):
    term_id: str
    module_id: str
    is_favorite: bool


class QuizletSessionSubmitRequest(BaseModel):
    mode: Literal["flashcards", "learn", "match", "test"]
    only_favorites: bool = False
    total_cards: int = Field(ge=1)
    learned_count: int = Field(ge=0)
    mistakes_count: int = Field(default=0, ge=0)
    mastered_term_ids: list[str] = Field(default_factory=list)
    learning_term_ids: list[str] = Field(default_factory=list)
    hard_term_ids: list[str] = Field(default_factory=list)
    duration_seconds: int = Field(default=120, ge=1, le=7200)


class QuizletSessionSubmitResponse(BaseModel):
    session_id: str
    learned_count: int
    mistakes_count: int
    hard_terms: list[TermResponse]
    mastery: ModuleMasteryBreakdown
    xp_awarded: int
    new_xp_total: int
    level: int
    leveled_up: bool
    streak_bonus_awarded: int
    current_streak: int
    coins_balance: int
