from datetime import date, datetime, timezone
import uuid
from sqlalchemy import Boolean, Date, DateTime, ForeignKey, Integer, JSON, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def new_uuid() -> str:
    return str(uuid.uuid4())


class User(Base):
    __tablename__ = "users"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    username: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(256), nullable=False)
    display_name: Mapped[str] = mapped_column(String(100), nullable=False)
    email: Mapped[str | None] = mapped_column(String(255), unique=True, index=True, nullable=True)
    bio: Mapped[str] = mapped_column(Text, default="", nullable=False)
    avatar_url: Mapped[str | None] = mapped_column(String(512), nullable=True)
    is_guest: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    # Gamification: XP / Levels (v9), Streaks & Simulated Currency
    xp_total: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    coins_balance: Mapped[int] = mapped_column(Integer, default=100, nullable=False)
    current_streak: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    longest_streak: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    last_study_date: Mapped[date | None] = mapped_column(Date, nullable=True)

    # v9 Pinned "Continue" card tracking ("course" | "module")
    last_active_type: Mapped[str | None] = mapped_column(String(24), nullable=True)
    last_active_id: Mapped[str | None] = mapped_column(String(36), nullable=True)

    # Settings & push reminders
    preferred_lang: Mapped[str] = mapped_column(String(10), default="ru", nullable=False)
    reminder_enabled: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    reminder_time: Mapped[str] = mapped_column(String(8), default="20:00", nullable=False)
    fcm_token: Mapped[str | None] = mapped_column(String(512), nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )

    courses = relationship("Course", back_populates="author", cascade="all, delete-orphan")
    reviews = relationship("CourseReview", back_populates="user", cascade="all, delete-orphan")
    activity_days = relationship("StudyActivityDay", back_populates="user", cascade="all, delete-orphan")
    transactions = relationship("CoinTransaction", back_populates="user", cascade="all, delete-orphan")
    mistakes = relationship("UserMistakeItem", back_populates="user", cascade="all, delete-orphan")
    achievements = relationship("UserAchievement", back_populates="user", cascade="all, delete-orphan")


class UserAchievement(Base):
    """Stores unlocked achievements and progress per user (v11)."""

    __tablename__ = "user_achievements"
    __table_args__ = (UniqueConstraint("user_id", "code", name="uq_user_achievement_code"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    code: Mapped[str] = mapped_column(String(64), index=True, nullable=False)
    progress: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    target: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    unlocked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    user = relationship("User", back_populates="achievements")


class StudyActivityDay(Base):
    """Drives GitHub-style teal heatmap & daily streak history (v9)."""

    __tablename__ = "study_activity_days"
    __table_args__ = (UniqueConstraint("user_id", "study_date", name="uq_user_study_date"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    study_date: Mapped[date] = mapped_column(Date, index=True, nullable=False)
    lessons_completed: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    cards_reviewed: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    mistakes_fixed: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    minutes_spent: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    xp_earned: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    coins_earned: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    user = relationship("User", back_populates="activity_days")


class CoinTransaction(Base):
    __tablename__ = "coin_transactions"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    amount: Mapped[int] = mapped_column(Integer, nullable=False)
    tx_type: Mapped[str] = mapped_column(String(48), index=True, nullable=False)
    description: Mapped[str] = mapped_column(String(255), default="", nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)

    user = relationship("User", back_populates="transactions")


class UserMistakeItem(Base):
    """
    v9 Stepik x Quizlet unified 'Работа над ошибками' queue.
    Collects mistakes from both 5-minute lesson quizzes ('lesson_quiz') and flashcards ('flashcard').
    """

    __tablename__ = "user_mistakes"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    source_type: Mapped[str] = mapped_column(String(24), index=True, nullable=False)  # lesson_quiz | flashcard
    course_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("courses.id", ondelete="CASCADE"), index=True, nullable=True
    )
    lesson_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("lessons.id", ondelete="CASCADE"), index=True, nullable=True
    )
    module_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("study_modules.id", ondelete="CASCADE"), index=True, nullable=True
    )
    term_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("flashcard_terms.id", ondelete="CASCADE"), index=True, nullable=True
    )

    prompt: Mapped[str] = mapped_column(Text, nullable=False)
    correct_answer: Mapped[str] = mapped_column(Text, nullable=False)
    user_answer: Mapped[str] = mapped_column(Text, default="", nullable=False)
    options: Mapped[list[str]] = mapped_column(JSON, default=list, nullable=False)
    explanation: Mapped[str] = mapped_column(Text, default="", nullable=False)

    wrong_count: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    is_resolved: Mapped[bool] = mapped_column(Boolean, default=False, index=True, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )

    user = relationship("User", back_populates="mistakes")
