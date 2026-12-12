from datetime import datetime, timezone
from typing import Annotated, Literal
from fastapi import APIRouter, Depends, File, Form, Header, HTTPException, Request, UploadFile, status
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.course import Course, Lesson, LessonCompletion
from app.models.quizlet import FavoriteTerm, FlashcardTerm, QuizletSessionResult, StudyModule
from app.models.user import User, UserMistakeItem
from app.routers.courses import _recalculate_enrollment_progress
from app.schemas.sync import (
    MediaUploadResponse,
    OfflineSyncRequest,
    OfflineSyncResponse,
    ReminderCandidateItem,
    ReminderTriggerResponse,
)
from app.services.gamification import (
    award_user_xp,
    compute_level_info,
    record_coin_transaction,
    record_flashcard_mistakes,
    record_lesson_mistakes,
    record_study_activity,
    upsert_term_mastery,
)
from app.services.media_storage import upload_image_media

router = APIRouter(tags=["Media, Offline Sync & Reminders"])


@router.post("/media/upload", response_model=MediaUploadResponse)
async def upload_media_endpoint(
    request: Request,
    _current_user: Annotated[User, Depends(get_current_user)],
    file: Annotated[UploadFile, File(...)],
    folder: Annotated[
        Literal["avatars", "course_covers", "lesson_images", "quiz_images", "flashcards", "general"],
        Form(),
    ] = "course_covers",
) -> MediaUploadResponse:
    forwarded_proto = request.headers.get("x-forwarded-proto")
    forwarded_host = request.headers.get("x-forwarded-host")
    if forwarded_proto and forwarded_host:
        base_url = f"{forwarded_proto}://{forwarded_host}".rstrip("/")
    else:
        base_url = str(request.base_url).rstrip("/")
    url, provider = await upload_image_media(file=file, folder=folder, base_url=base_url)
    return MediaUploadResponse(url=url, provider=provider, folder=folder)


@router.post("/sync/offline", response_model=OfflineSyncResponse)
def sync_offline_hive_state(
    payload: OfflineSyncRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> OfflineSyncResponse:
    synced_lessons = 0
    synced_favorites = 0
    synced_term_statuses = 0
    synced_resolved_mistakes = 0
    synced_sessions = 0
    total_xp_awarded = 0
    total_coins_awarded = 0
    touched_courses: dict[str, Course] = {}

    for item in payload.completed_lessons:
        lesson = db.get(Lesson, item.lesson_id)
        if lesson is None:
            continue
        course = touched_courses.get(lesson.course_id) or db.get(Course, lesson.course_id)
        if course is None:
            continue
        touched_courses[course.id] = course

        if item.mistakes:
            record_lesson_mistakes(
                db,
                user_id=current_user.id,
                course_id=course.id,
                lesson_id=lesson.id,
                mistakes=item.mistakes,
            )

        existing = db.scalar(
            select(LessonCompletion).where(
                LessonCompletion.user_id == current_user.id,
                LessonCompletion.lesson_id == lesson.id,
            )
        )
        if existing is None:
            db.add(
                LessonCompletion(
                    user_id=current_user.id,
                    course_id=course.id,
                    lesson_id=lesson.id,
                    score=item.score,
                    max_score=item.max_score,
                    time_spent_seconds=item.time_spent_seconds,
                )
            )
            synced_lessons += 1
            xp_gain = settings.lesson_completion_xp
            award_user_xp(current_user, xp_gain)
            total_xp_awarded += xp_gain

            if lesson.reward_coins > 0:
                record_coin_transaction(
                    db,
                    current_user,
                    amount=lesson.reward_coins,
                    tx_type="lesson_reward",
                    description=f"Оффлайн-синхронизация урока «{lesson.title}»",
                )
                total_coins_awarded += lesson.reward_coins

            act_date = item.completed_at.date() if item.completed_at else None
            streak_bonus = record_study_activity(
                db,
                current_user,
                lessons_delta=1,
                minutes_delta=max(1, round(item.time_spent_seconds / 60)),
                xp_earned_delta=xp_gain,
                coins_earned_delta=lesson.reward_coins,
                activity_date=act_date,
            )
            total_coins_awarded += streak_bonus

    for course in touched_courses.values():
        _recalculate_enrollment_progress(db, current_user.id, course)

    for fav_item in payload.favorite_toggles:
        term_row = db.get(FlashcardTerm, fav_item.term_id)
        if term_row is None:
            continue
        existing_fav = db.scalar(
            select(FavoriteTerm).where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.term_id == term_row.id,
            )
        )
        if fav_item.is_favorite and existing_fav is None:
            db.add(
                FavoriteTerm(
                    user_id=current_user.id,
                    module_id=term_row.module_id,
                    term_id=term_row.id,
                )
            )
            synced_favorites += 1
        elif not fav_item.is_favorite and existing_fav is not None:
            db.delete(existing_fav)
            synced_favorites += 1

    for st_item in payload.term_status_updates:
        term_row = db.get(FlashcardTerm, st_item.term_id)
        if term_row is None:
            continue
        upsert_term_mastery(
            db,
            user_id=current_user.id,
            module_id=term_row.module_id,
            term_id=term_row.id,
            new_status=st_item.status,
        )
        synced_term_statuses += 1

    if payload.resolved_mistake_ids:
        mistake_rows = list(
            db.scalars(
                select(UserMistakeItem).where(
                    UserMistakeItem.user_id == current_user.id,
                    UserMistakeItem.id.in_(payload.resolved_mistake_ids),
                    UserMistakeItem.is_resolved.is_(False),
                )
            )
        )
        for m in mistake_rows:
            m.is_resolved = True
            synced_resolved_mistakes += 1

    for sess_item in payload.quizlet_sessions:
        module = db.get(StudyModule, sess_item.module_id)
        if module is None:
            continue
        db.add(
            QuizletSessionResult(
                user_id=current_user.id,
                module_id=module.id,
                mode=sess_item.mode,
                only_favorites=sess_item.only_favorites,
                total_cards=sess_item.total_cards,
                learned_count=sess_item.learned_count,
                mistakes_count=sess_item.mistakes_count,
                hard_term_ids=sess_item.hard_term_ids,
                duration_seconds=sess_item.duration_seconds,
            )
        )
        for tid in sess_item.mastered_term_ids:
            upsert_term_mastery(
                db, user_id=current_user.id, module_id=module.id, term_id=tid, new_status="mastered"
            )
        for tid in sess_item.learning_term_ids:
            upsert_term_mastery(
                db, user_id=current_user.id, module_id=module.id, term_id=tid, new_status="learning"
            )
        if sess_item.hard_term_ids:
            hard_rows = list(
                db.scalars(
                    select(FlashcardTerm).where(
                        FlashcardTerm.module_id == module.id,
                        FlashcardTerm.id.in_(sess_item.hard_term_ids),
                    )
                )
            )
            for t in hard_rows:
                upsert_term_mastery(
                    db,
                    user_id=current_user.id,
                    module_id=module.id,
                    term_id=t.id,
                    new_status="learning",
                    is_mistake=True,
                )
            record_flashcard_mistakes(db, user_id=current_user.id, module_id=module.id, terms=hard_rows)

        synced_sessions += 1
        xp_gain = settings.quizlet_session_xp
        award_user_xp(current_user, xp_gain)
        total_xp_awarded += xp_gain
        streak_bonus = record_study_activity(
            db,
            current_user,
            cards_delta=sess_item.total_cards,
            minutes_delta=max(1, round(sess_item.duration_seconds / 60)),
            xp_earned_delta=xp_gain,
        )
        total_coins_awarded += streak_bonus

    db.commit()
    db.refresh(current_user)
    level_info = compute_level_info(current_user.xp_total)

    return OfflineSyncResponse(
        synced_lessons=synced_lessons,
        synced_favorites=synced_favorites,
        synced_term_statuses=synced_term_statuses,
        synced_resolved_mistakes=synced_resolved_mistakes,
        synced_quizlet_sessions=synced_sessions,
        xp_awarded=total_xp_awarded,
        new_xp_total=level_info.xp_total,
        level=level_info.level,
        coins_awarded=total_coins_awarded,
        new_coins_balance=current_user.coins_balance,
        current_streak=current_user.current_streak,
    )


@router.post("/notifications/trigger-reminders", response_model=ReminderTriggerResponse)
def trigger_daily_streak_reminders(
    db: Annotated[Session, Depends(get_db)],
    x_scheduler_secret: Annotated[str | None, Header()] = None,
) -> ReminderTriggerResponse:
    """Endpoint designed for Google Cloud Scheduler push reminder cron jobs."""
    if not x_scheduler_secret or x_scheduler_secret != settings.scheduler_secret:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Invalid scheduler secret.",
        )

    today = datetime.now(timezone.utc).date()
    users_to_remind = list(
        db.scalars(
            select(User).where(
                User.reminder_enabled.is_(True),
                or_(User.last_study_date.is_(None), User.last_study_date < today),
            )
        )
    )

    candidates = [
        ReminderCandidateItem(
            user_id=u.id,
            username=u.username,
            reminder_time=u.reminder_time,
            current_streak=u.current_streak,
            has_fcm_token=bool(u.fcm_token),
        )
        for u in users_to_remind
    ]
    dispatched = sum(1 for c in candidates if c.has_fcm_token)

    return ReminderTriggerResponse(
        checked_date=today.isoformat(),
        candidates_count=len(candidates),
        dispatched_count=dispatched,
        candidates=candidates,
    )
