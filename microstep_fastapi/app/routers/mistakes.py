from typing import Annotated
from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.user import User, UserMistakeItem
from app.schemas.mistakes import (
    MistakeItemResponse,
    MistakesSessionCompleteRequest,
    MistakesSessionCompleteResponse,
    MistakesWorkoutQueueResponse,
)
from app.services.gamification import (
    award_user_xp,
    compute_level_info,
    count_pending_mistakes,
    record_study_activity,
    upsert_term_mastery,
)

router = APIRouter(prefix="/mistakes", tags=["Mistakes Workout (v9 Stepik x Quizlet)"])


@router.get("", response_model=MistakesWorkoutQueueResponse)
def get_mistakes_workout_queue(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
    limit: int = Query(default=15, ge=1, le=50),
) -> MistakesWorkoutQueueResponse:
    """
    v9 'Работа над ошибками': returns a fast 2-minute workout combining recent unresolved
    mistakes from 5-minute lesson quizzes and Quizlet flashcards.
    """
    total_unresolved = count_pending_mistakes(db, current_user.id)
    rows = list(
        db.scalars(
            select(UserMistakeItem)
            .where(
                UserMistakeItem.user_id == current_user.id,
                UserMistakeItem.is_resolved.is_(False),
            )
            .order_by(UserMistakeItem.updated_at.desc())
            .limit(limit)
        )
    )

    return MistakesWorkoutQueueResponse(
        total_unresolved=total_unresolved,
        estimated_minutes=2 if rows else 0,
        items=[
            MistakeItemResponse(
                id=m.id,
                source_type=m.source_type,  # type: ignore[arg-type]
                course_id=m.course_id,
                lesson_id=m.lesson_id,
                module_id=m.module_id,
                term_id=m.term_id,
                prompt=m.prompt,
                correct_answer=m.correct_answer,
                user_answer=m.user_answer,
                options=m.options or [],
                explanation=m.explanation,
                wrong_count=m.wrong_count,
                created_at=m.created_at,
            )
            for m in rows
        ],
    )


@router.post("/complete-session", response_model=MistakesSessionCompleteResponse)
def complete_mistakes_workout_session(
    payload: MistakesSessionCompleteRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> MistakesSessionCompleteResponse:
    resolved_count = 0
    if payload.resolved_mistake_ids:
        resolved_rows = list(
            db.scalars(
                select(UserMistakeItem).where(
                    UserMistakeItem.user_id == current_user.id,
                    UserMistakeItem.id.in_(payload.resolved_mistake_ids),
                    UserMistakeItem.is_resolved.is_(False),
                )
            )
        )
        for m in resolved_rows:
            m.is_resolved = True
            resolved_count += 1
            if m.source_type == "flashcard" and m.module_id and m.term_id:
                upsert_term_mastery(
                    db,
                    user_id=current_user.id,
                    module_id=m.module_id,
                    term_id=m.term_id,
                    new_status="mastered",
                )

    if payload.still_wrong_mistake_ids:
        wrong_rows = list(
            db.scalars(
                select(UserMistakeItem).where(
                    UserMistakeItem.user_id == current_user.id,
                    UserMistakeItem.id.in_(payload.still_wrong_mistake_ids),
                )
            )
        )
        for m in wrong_rows:
            m.wrong_count += 1
            m.is_resolved = False

    xp_awarded = settings.mistakes_workout_xp if resolved_count > 0 else 0
    if xp_awarded > 0:
        level_info, leveled_up = award_user_xp(current_user, xp_awarded)
    else:
        level_info, leveled_up = compute_level_info(current_user.xp_total), False

    streak_bonus = 0
    if resolved_count > 0 or payload.still_wrong_mistake_ids:
        streak_bonus = record_study_activity(
            db,
            current_user,
            mistakes_fixed_delta=resolved_count,
            minutes_delta=max(1, round(payload.duration_seconds / 60)),
            xp_earned_delta=xp_awarded,
        )

    db.flush()
    remaining = count_pending_mistakes(db, current_user.id)
    db.commit()
    db.refresh(current_user)

    return MistakesSessionCompleteResponse(
        resolved_count=resolved_count,
        remaining_unresolved=remaining,
        xp_awarded=xp_awarded,
        new_xp_total=level_info.xp_total,
        level=level_info.level,
        leveled_up=leveled_up,
        rank_code=level_info.rank_code,
        rank_title=level_info.rank_title,
        streak_bonus_awarded=streak_bonus,
        current_streak=current_user.current_streak,
        coins_balance=current_user.coins_balance,
    )
