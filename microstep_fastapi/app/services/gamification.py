from datetime import date, datetime, timedelta, timezone
from fastapi import HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.course import CourseEnrollment, LessonCompletion
from app.models.quizlet import FlashcardTerm, StudyModule, UserTermProgress
from app.models.user import CoinTransaction, StudyActivityDay, User, UserAchievement, UserMistakeItem, utcnow
from app.schemas.courses import LessonMistakeInput
from app.schemas.profile import AchievementItem, HeatmapDayItem, LevelProgressInfo
from app.schemas.quizlet import ModuleMasteryBreakdown

RANKS_BY_MIN_LEVEL: list[tuple[int, str, str]] = [
    (20, "master", "Мастер микрообучения"),
    (12, "expert", "Эксперт"),
    (7, "scholar", "Знаток"),
    (4, "practitioner", "Практик"),
    (2, "explorer", "Исследователь"),
    (1, "novice", "Новичок"),
]


def compute_level_info(xp_total: int) -> LevelProgressInfo:
    """
    Smooth progressive XP curve:
    Level 1 -> 2 needs 100 XP, Level 2 -> 3 needs 150 XP, Level L -> L+1 needs (50 + 50*L) XP.
    """
    safe_xp = max(0, xp_total)
    level = 1
    remaining = safe_xp
    needed = 100

    while remaining >= needed:
        remaining -= needed
        level += 1
        needed = 50 + 50 * level

    rank_code, rank_title = "novice", "Новичок"
    for min_lvl, code, title in RANKS_BY_MIN_LEVEL:
        if level >= min_lvl:
            rank_code, rank_title = code, title
            break

    pct = round((remaining / needed) * 100.0, 1) if needed > 0 else 100.0
    return LevelProgressInfo(
        xp_total=safe_xp,
        level=level,
        current_level_xp=remaining,
        next_level_xp=needed,
        level_progress_percent=pct,
        rank_code=rank_code,
        rank_title=rank_title,
    )


def award_user_xp(user: User, xp_delta: int) -> tuple[LevelProgressInfo, bool]:
    """Adds XP to user and returns (new_level_info, leveled_up)."""
    before = compute_level_info(user.xp_total)
    if xp_delta > 0:
        user.xp_total += xp_delta
    after = compute_level_info(user.xp_total)
    return after, after.level > before.level


def build_heatmap_cell(day: StudyActivityDay) -> HeatmapDayItem:
    """
    GitHub-style 5-level intensity (0..4) for Deep Teal (#0D9488) shading.
    Activity units = 5-minute lessons + card sets (every 5 cards = 1 unit) + mistake workouts.
    """
    card_units = 1 if day.cards_reviewed > 0 and day.cards_reviewed < 5 else (day.cards_reviewed // 5)
    mistake_units = 1 if day.mistakes_fixed > 0 else 0
    units = day.lessons_completed + card_units + mistake_units

    if units <= 0:
        intensity = 0
    elif units == 1:
        intensity = 1
    elif units <= 3:
        intensity = 2
    elif units <= 5:
        intensity = 3
    else:
        intensity = 4

    return HeatmapDayItem(
        study_date=day.study_date,
        lessons_completed=day.lessons_completed,
        cards_reviewed=day.cards_reviewed,
        mistakes_fixed=day.mistakes_fixed,
        minutes_spent=day.minutes_spent,
        xp_earned=day.xp_earned,
        coins_earned=day.coins_earned,
        activity_units=units,
        intensity_level=intensity,
    )


def record_coin_transaction(
    db: Session,
    user: User,
    amount: int,
    tx_type: str,
    description: str = "",
) -> CoinTransaction:
    if amount < 0 and user.coins_balance + amount < 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Недостаточно игровой валюты на балансе.",
        )
    user.coins_balance += amount
    tx = CoinTransaction(
        user_id=user.id,
        amount=amount,
        tx_type=tx_type,
        description=description,
    )
    db.add(tx)
    return tx


def record_study_activity(
    db: Session,
    user: User,
    *,
    lessons_delta: int = 0,
    cards_delta: int = 0,
    mistakes_fixed_delta: int = 0,
    minutes_delta: int = 0,
    xp_earned_delta: int = 0,
    coins_earned_delta: int = 0,
    activity_date: date | None = None,
) -> int:
    """Updates daily study heatmap & consecutive day streak. Returns streak bonus coins awarded."""
    target_date = activity_date or datetime.now(timezone.utc).date()

    day_row = db.scalar(
        select(StudyActivityDay).where(
            StudyActivityDay.user_id == user.id,
            StudyActivityDay.study_date == target_date,
        )
    )
    if day_row is None:
        day_row = StudyActivityDay(
            user_id=user.id,
            study_date=target_date,
            lessons_completed=0,
            cards_reviewed=0,
            mistakes_fixed=0,
            minutes_spent=0,
            xp_earned=0,
            coins_earned=0,
        )
        db.add(day_row)

    streak_bonus = 0
    if user.last_study_date is None:
        user.current_streak = 1
        user.last_study_date = target_date
        streak_bonus = settings.daily_streak_bonus_coins
    elif target_date == user.last_study_date:
        pass
    elif target_date == user.last_study_date + timedelta(days=1):
        user.current_streak += 1
        user.last_study_date = target_date
        streak_bonus = settings.daily_streak_bonus_coins
    elif target_date > user.last_study_date + timedelta(days=1):
        user.current_streak = 1
        user.last_study_date = target_date
        streak_bonus = settings.daily_streak_bonus_coins

    if user.current_streak > user.longest_streak:
        user.longest_streak = user.current_streak

    if streak_bonus > 0:
        record_coin_transaction(
            db,
            user,
            amount=streak_bonus,
            tx_type="streak_bonus",
            description=f"Ежедневный бонус за серию ({user.current_streak} дн.)",
        )

    day_row.lessons_completed += max(0, lessons_delta)
    day_row.cards_reviewed += max(0, cards_delta)
    day_row.mistakes_fixed += max(0, mistakes_fixed_delta)
    day_row.minutes_spent += max(0, minutes_delta)
    day_row.xp_earned += max(0, xp_earned_delta)
    day_row.coins_earned += max(0, coins_earned_delta) + streak_bonus
    return streak_bonus


def compute_module_mastery(db: Session, module: StudyModule, user: User | None) -> ModuleMasteryBreakdown:
    total = max(0, module.terms_count)
    if total == 0 or user is None:
        return ModuleMasteryBreakdown(new_count=total, learning_count=0, mastered_count=0, mastered_percent=0.0)

    rows = db.execute(
        select(UserTermProgress.status, func.count(UserTermProgress.id))
        .where(
            UserTermProgress.user_id == user.id,
            UserTermProgress.module_id == module.id,
        )
        .group_by(UserTermProgress.status)
    ).all()
    counts = {r[0]: int(r[1]) for r in rows}
    learning = counts.get("learning", 0)
    mastered = counts.get("mastered", 0)
    new_cnt = max(0, total - learning - mastered)
    pct = round(min(100.0, (mastered / total) * 100.0), 1)
    return ModuleMasteryBreakdown(
        new_count=new_cnt,
        learning_count=learning,
        mastered_count=mastered,
        mastered_percent=pct,
    )


def upsert_term_mastery(
    db: Session,
    *,
    user_id: str,
    module_id: str,
    term_id: str,
    new_status: str,
    is_mistake: bool = False,
) -> UserTermProgress:
    prog = db.scalar(
        select(UserTermProgress).where(
            UserTermProgress.user_id == user_id,
            UserTermProgress.term_id == term_id,
        )
    )
    if prog is None:
        prog = UserTermProgress(
            user_id=user_id,
            module_id=module_id,
            term_id=term_id,
            status=new_status,
            correct_streak=1 if new_status == "mastered" else 0,
            mistakes_count=1 if is_mistake else 0,
        )
        db.add(prog)
    else:
        prog.status = new_status
        if is_mistake:
            prog.mistakes_count += 1
            prog.correct_streak = 0
        elif new_status == "mastered":
            prog.correct_streak += 1
    return prog


def record_lesson_mistakes(
    db: Session,
    *,
    user_id: str,
    course_id: str,
    lesson_id: str,
    mistakes: list[LessonMistakeInput],
) -> int:
    recorded = 0
    for m in mistakes:
        prompt_clean = m.prompt.strip()
        existing = db.scalar(
            select(UserMistakeItem).where(
                UserMistakeItem.user_id == user_id,
                UserMistakeItem.source_type == "lesson_quiz",
                UserMistakeItem.lesson_id == lesson_id,
                UserMistakeItem.prompt == prompt_clean,
            )
        )
        if existing is None:
            db.add(
                UserMistakeItem(
                    user_id=user_id,
                    source_type="lesson_quiz",
                    course_id=course_id,
                    lesson_id=lesson_id,
                    prompt=prompt_clean,
                    correct_answer=m.correct_answer.strip(),
                    user_answer=m.user_answer.strip(),
                    options=m.options,
                    explanation=m.explanation.strip(),
                    wrong_count=1,
                    is_resolved=False,
                )
            )
        else:
            existing.wrong_count += 1
            existing.user_answer = m.user_answer.strip()
            existing.correct_answer = m.correct_answer.strip()
            existing.is_resolved = False
        recorded += 1
    return recorded


def record_flashcard_mistakes(
    db: Session,
    *,
    user_id: str,
    module_id: str,
    terms: list[FlashcardTerm],
) -> int:
    recorded = 0
    for t in terms:
        existing = db.scalar(
            select(UserMistakeItem).where(
                UserMistakeItem.user_id == user_id,
                UserMistakeItem.source_type == "flashcard",
                UserMistakeItem.term_id == t.id,
            )
        )
        if existing is None:
            db.add(
                UserMistakeItem(
                    user_id=user_id,
                    source_type="flashcard",
                    module_id=module_id,
                    term_id=t.id,
                    prompt=t.term,
                    correct_answer=t.definition,
                    wrong_count=1,
                    is_resolved=False,
                )
            )
        else:
            existing.wrong_count += 1
            existing.prompt = t.term
            existing.correct_answer = t.definition
            existing.is_resolved = False
        recorded += 1
    return recorded


def count_pending_mistakes(db: Session, user_id: str) -> int:
    return int(
        db.scalar(
            select(func.count(UserMistakeItem.id)).where(
                UserMistakeItem.user_id == user_id,
                UserMistakeItem.is_resolved.is_(False),
            )
        )
        or 0
    )


ACHIEVEMENT_DEFINITIONS: list[tuple[str, str, str, str, int]] = [
    ("first_course", "Первый курс", "Завершите свой первый курс", "menu_book", 1),
    ("streak_7", "Серия 7 дней", "Учитесь 7 дней подряд", "local_fire_department", 7),
    ("courses_5", "5 курсов", "Пройдите 5 курсов", "track_changes", 5),
    ("lessons_50", "50 уроков", "Завершите 50 пятиминутных уроков", "bolt", 50),
    ("words_1000", "1000 слов", "Выучите 1000 терминов в карточках", "workspace_premium", 1000),
    ("mistakes_fixer", "Мастер работы над ошибками", "Исправьте 10 ошибок", "verified", 10),
]


def compute_average_score_percent(db: Session, user_id: str) -> float:
    rows = db.execute(
        select(LessonCompletion.score, LessonCompletion.max_score).where(
            LessonCompletion.user_id == user_id,
            LessonCompletion.max_score > 0,
        )
    ).all()
    if not rows:
        return 0.0
    total_score = sum(r[0] for r in rows)
    total_max = sum(r[1] for r in rows)
    if total_max <= 0:
        return 0.0
    return round(min(100.0, (total_score / total_max) * 100.0), 1)


def sync_user_achievements(db: Session, user: User) -> tuple[list[AchievementItem], list[AchievementItem]]:
    """Evaluates user progress across 6 MVP achievements, upserts DB rows, and returns (all, newly_unlocked)."""
    completed_courses = int(
        db.scalar(
            select(func.count(CourseEnrollment.id)).where(
                CourseEnrollment.user_id == user.id,
                CourseEnrollment.is_completed.is_(True),
            )
        )
        or 0
    )
    total_lessons = int(
        db.scalar(
            select(func.coalesce(func.sum(StudyActivityDay.lessons_completed), 0)).where(
                StudyActivityDay.user_id == user.id
            )
        )
        or 0
    )
    total_mistakes_fixed = int(
        db.scalar(
            select(func.coalesce(func.sum(StudyActivityDay.mistakes_fixed), 0)).where(
                StudyActivityDay.user_id == user.id
            )
        )
        or 0
    )
    mastered_words = int(
        db.scalar(
            select(func.count(UserTermProgress.id)).where(
                UserTermProgress.user_id == user.id,
                UserTermProgress.status == "mastered",
            )
        )
        or 0
    )
    best_streak = max(user.current_streak, user.longest_streak)

    metric_by_code = {
        "first_course": completed_courses,
        "streak_7": best_streak,
        "courses_5": completed_courses,
        "lessons_50": total_lessons,
        "words_1000": mastered_words,
        "mistakes_fixer": total_mistakes_fixed,
    }

    existing_rows = {
        row.code: row
        for row in db.scalars(select(UserAchievement).where(UserAchievement.user_id == user.id))
    }

    all_items: list[AchievementItem] = []
    newly_unlocked: list[AchievementItem] = []
    now = utcnow()

    for code, title, description, icon, target in ACHIEVEMENT_DEFINITIONS:
        raw_val = metric_by_code.get(code, 0)
        progress = min(raw_val, target)
        unlocked_now = raw_val >= target

        row = existing_rows.get(code)
        was_unlocked = row is not None and row.unlocked_at is not None

        if row is None:
            row = UserAchievement(
                user_id=user.id,
                code=code,
                progress=progress,
                target=target,
                unlocked_at=now if unlocked_now else None,
            )
            db.add(row)
        else:
            row.progress = max(row.progress, progress)
            row.target = target
            if unlocked_now and row.unlocked_at is None:
                row.unlocked_at = now

        is_unlocked = row.unlocked_at is not None
        item = AchievementItem(
            code=code,
            title=title,
            description=description,
            icon=icon,
            progress=row.progress,
            target=row.target,
            is_unlocked=is_unlocked,
            unlocked_at=row.unlocked_at,
        )
        all_items.append(item)
        if is_unlocked and not was_unlocked:
            newly_unlocked.append(item)

    return all_items, newly_unlocked
