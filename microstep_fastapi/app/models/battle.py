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


class Battlefield(Base):
    __tablename__ = "battlefields"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    owner_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    title: Mapped[str] = mapped_column(String(200), index=True, nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    visibility: Mapped[str] = mapped_column(String(16), default="code", index=True, nullable=False)  # public | code
    answer_time_sec: Mapped[int] = mapped_column(Integer, default=15, nullable=False)  # 5 | 10 | 15 | 30
    pick_time_sec: Mapped[int] = mapped_column(Integer, default=7, nullable=False)  # 5 | 7 | 10
    scoring_mode: Mapped[str] = mapped_column(String(24), default="speed_bonus", nullable=False)  # fixed | speed_bonus
    max_questions: Mapped[int | None] = mapped_column(Integer, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False
    )

    owner = relationship("User")
    questions = relationship(
        "BattlefieldQuestion",
        back_populates="battlefield",
        cascade="all, delete-orphan",
        passive_deletes=True,
        order_by="BattlefieldQuestion.order_index",
    )
    rooms = relationship(
        "BattleRoom",
        back_populates="battlefield",
        cascade="all, delete-orphan",
        passive_deletes=True,
    )


class BattlefieldQuestion(Base):
    __tablename__ = "battlefield_questions"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    battlefield_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("battlefields.id", ondelete="CASCADE"), index=True, nullable=False
    )
    text: Mapped[str] = mapped_column(Text, nullable=False)
    options_json: Mapped[list[str]] = mapped_column(JSON, nullable=False)
    correct_index: Mapped[int] = mapped_column(Integer, nullable=False)
    picker_label: Mapped[str | None] = mapped_column(String(64), nullable=True)
    difficulty: Mapped[str] = mapped_column(String(16), default="medium", nullable=False)  # easy | medium | hard
    order_index: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    battlefield = relationship("Battlefield", back_populates="questions")


class BattleRoom(Base):
    __tablename__ = "battle_rooms"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    room_code: Mapped[str] = mapped_column(String(4), unique=True, index=True, nullable=False)
    battlefield_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("battlefields.id", ondelete="CASCADE"), index=True, nullable=False
    )
    host_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    is_public: Mapped[bool] = mapped_column(Boolean, default=False, index=True, nullable=False)
    status: Mapped[str] = mapped_column(String(24), default="lobby", index=True, nullable=False)  # lobby | in_progress | finished
    max_players: Mapped[int] = mapped_column(Integer, default=10, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True, nullable=False)

    battlefield = relationship("Battlefield", back_populates="rooms")
    host = relationship("User")
    participants = relationship(
        "BattleRoomParticipant",
        back_populates="room",
        cascade="all, delete-orphan",
        passive_deletes=True,
        order_by="BattleRoomParticipant.joined_at",
    )


class BattleRoomParticipant(Base):
    __tablename__ = "battle_room_participants"
    __table_args__ = (UniqueConstraint("room_id", "player_id", name="uq_battle_room_player"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    room_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("battle_rooms.id", ondelete="CASCADE"), index=True, nullable=False
    )
    player_id: Mapped[str] = mapped_column(String(64), index=True, nullable=False)
    display_name: Mapped[str] = mapped_column(String(100), nullable=False)
    joined_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)

    room = relationship("BattleRoom", back_populates="participants")
