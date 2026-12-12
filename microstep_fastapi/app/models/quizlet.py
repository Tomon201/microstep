from datetime import datetime
from sqlalchemy import (
    Boolean,
    DateTime,
    ForeignKey,
    Integer,
    JSON,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.user import new_uuid, utcnow


class Folder(Base):
    __tablename__ = "folders"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    owner_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    title: Mapped[str] = mapped_column(String(200), index=True, nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    color_hex: Mapped[str] = mapped_column(String(16), default="#0D9488", nullable=False)
    icon_name: Mapped[str] = mapped_column(String(32), default="folder", nullable=False)
    is_public: Mapped[bool] = mapped_column(Boolean, default=True, index=True, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )

    owner = relationship("User")
    modules = relationship("StudyModule", back_populates="folder")


class UserSavedFolder(Base):
    """Tracks public folders started/saved by another user ('Мои папки: созданные и начатые')."""

    __tablename__ = "user_saved_folders"
    __table_args__ = (UniqueConstraint("user_id", "folder_id", name="uq_user_saved_folder"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    folder_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("folders.id", ondelete="CASCADE"), index=True, nullable=False
    )
    saved_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


class StudyModule(Base):
    __tablename__ = "study_modules"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    owner_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    folder_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("folders.id", ondelete="SET NULL"), index=True, nullable=True
    )
    title: Mapped[str] = mapped_column(String(200), index=True, nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    color_hex: Mapped[str] = mapped_column(String(16), default="#0D9488", nullable=False)
    icon_name: Mapped[str] = mapped_column(String(32), default="folder", nullable=False)
    is_public: Mapped[bool] = mapped_column(Boolean, default=True, index=True, nullable=False)
    terms_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )

    owner = relationship("User")
    folder = relationship("Folder", back_populates="modules")
    terms = relationship(
        "FlashcardTerm",
        back_populates="module",
        cascade="all, delete-orphan",
        order_by="FlashcardTerm.order_index",
    )


class FlashcardTerm(Base):
    __tablename__ = "flashcard_terms"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    module_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("study_modules.id", ondelete="CASCADE"), index=True, nullable=False
    )
    term: Mapped[str] = mapped_column(Text, nullable=False)
    definition: Mapped[str] = mapped_column(Text, nullable=False)
    image_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    order_index: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)

    module = relationship("StudyModule", back_populates="terms")


class FavoriteTerm(Base):
    __tablename__ = "favorite_terms"
    __table_args__ = (UniqueConstraint("user_id", "term_id", name="uq_user_favorite_term"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    module_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("study_modules.id", ondelete="CASCADE"), index=True, nullable=False
    )
    term_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("flashcard_terms.id", ondelete="CASCADE"), index=True, nullable=False
    )
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


class UserTermProgress(Base):
    """
    v9 3-state word mastery tracker per user:
    'new' (серый — Новые) | 'learning' (янтарный — В процессе) | 'mastered' (зелёный — Выучено).
    """

    __tablename__ = "user_term_progress"
    __table_args__ = (UniqueConstraint("user_id", "term_id", name="uq_user_term_progress"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    module_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("study_modules.id", ondelete="CASCADE"), index=True, nullable=False
    )
    term_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("flashcard_terms.id", ondelete="CASCADE"), index=True, nullable=False
    )
    status: Mapped[str] = mapped_column(String(24), default="new", index=True, nullable=False)
    correct_streak: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    mistakes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )


class QuizletSessionResult(Base):
    __tablename__ = "quizlet_sessions"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    module_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("study_modules.id", ondelete="CASCADE"), index=True, nullable=False
    )
    mode: Mapped[str] = mapped_column(String(32), nullable=False)  # flashcards | learn | match
    only_favorites: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    total_cards: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    learned_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    mistakes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    hard_term_ids: Mapped[list[str]] = mapped_column(JSON, default=list, nullable=False)
    duration_seconds: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    completed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
