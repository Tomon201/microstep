from datetime import date, datetime, timedelta, timezone
from typing import Annotated, Literal
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.course import Course, CourseBookmark, CourseEnrollment
from app.models.quizlet import Folder, StudyModule, UserTermProgress
from app.models.user import CoinTransaction, StudyActivityDay, User
from app.schemas.auth import UserSummaryResponse
from app.schemas.profile import (
    CoinPackInfo,
    CoinTransactionResponse,
    ProfileCourseItem,
    ProfileDashboardResponse,
    ProfileDetailedStatsResponse,
    ProfileStatsSummary,
    ProfileUpdateRequest,
    SimulatedPurchaseRequest,
    StatsBarItem,
    UserSettingsUpdateRequest,
    WalletResponse,
)
from app.services.gamification import (
    build_heatmap_cell,
    compute_average_score_percent,
    compute_level_info,
    count_pending_mistakes,
    record_coin_transaction,
    sync_user_achievements,
)

router = APIRouter(tags=["Profile & Wallet"])

PACK_AMOUNTS = {
    "small_100": 100,
    "medium_300": 300,
    "large_1000": 1000,
    "pack_100": 100,
    "pack_300": 300,
    "pack_600": 600,
    "pack_1200": 1200,
    "pack_2500": 2500,
}

WALLET_PACKS: list[CoinPackInfo] = [
    CoinPackInfo(pack_id="pack_100", coins=100, price_kzt=500, subtitle="Для старта"),
    CoinPackInfo(pack_id="pack_300", coins=300, price_kzt=1250, subtitle="Выгодный набор", bonus_badge="+10%"),
    CoinPackInfo(
        pack_id="pack_600",
        coins=600,
        price_kzt=2000,
        subtitle="Больше возможностей",
        bonus_badge="Популярно",
        is_popular=True,
    ),
    CoinPackInfo(pack_id="pack_1200", coins=1200, price_kzt=3500, subtitle="Для активного обучения", bonus_badge="+20%"),
    CoinPackInfo(pack_id="pack_2500", coins=2500, price_kzt=6000, subtitle="Максимальная выгода", bonus_badge="+30%"),
]

WEEKDAY_LABELS_RU = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
MONTH_LABELS_RU = ["Янв", "Фев", "Мар", "Апр", "Май", "Июн", "Июл", "Авг", "Сен", "Окт", "Ноя", "Дек"]


@router.get("/profile/me", response_model=ProfileDashboardResponse)
def get_my_profile_dashboard(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ProfileDashboardResponse:
    calendar_rows = list(
        db.scalars(
            select(StudyActivityDay)
            .where(StudyActivityDay.user_id == current_user.id)
            .order_by(StudyActivityDay.study_date.desc())
            .limit(366)
        )
    )

    total_lessons = sum(d.lessons_completed for d in calendar_rows)
    total_cards = sum(d.cards_reviewed for d in calendar_rows)
    total_mistakes_fixed = sum(d.mistakes_fixed for d in calendar_rows)
    total_minutes = sum(d.minutes_spent for d in calendar_rows)

    created_courses_rows = list(
        db.scalars(
            select(Course)
            .where(Course.author_id == current_user.id)
            .order_by(Course.created_at.desc())
        )
    )
    enrollments = list(
        db.scalars(
            select(CourseEnrollment)
            .where(CourseEnrollment.user_id == current_user.id)
            .order_by(CourseEnrollment.last_accessed_at.desc())
        )
    )
    enrollment_map = {e.course_id: e for e in enrollments}

    enrolled_course_ids = [e.course_id for e in enrollments]
    enrolled_courses_rows: list[Course] = []
    if enrolled_course_ids:
        courses_by_id = {
            c.id: c
            for c in db.scalars(select(Course).where(Course.id.in_(enrolled_course_ids)))
        }
        enrolled_courses_rows = [courses_by_id[cid] for cid in enrolled_course_ids if cid in courses_by_id]

    created_folders_count = (
        db.scalar(select(func.count(Folder.id)).where(Folder.owner_id == current_user.id)) or 0
    )
    created_modules_count = (
        db.scalar(select(func.count(StudyModule.id)).where(StudyModule.owner_id == current_user.id)) or 0
    )
    bookmarked_courses_count = (
        db.scalar(select(func.count(CourseBookmark.id)).where(CourseBookmark.user_id == current_user.id)) or 0
    )
    mastered_words_count = (
        db.scalar(
            select(func.count(UserTermProgress.id)).where(
                UserTermProgress.user_id == current_user.id,
                UserTermProgress.status == "mastered",
            )
        )
        or 0
    )
    completed_courses_count = sum(1 for e in enrollments if e.is_completed)
    average_score = compute_average_score_percent(db, current_user.id)
    achievements, newly_unlocked = sync_user_achievements(db, current_user)
    if newly_unlocked:
        db.commit()

    def _to_profile_course(course: Course) -> ProfileCourseItem:
        enr = enrollment_map.get(course.id)
        return ProfileCourseItem(
            id=course.id,
            title=course.title,
            cover_url=course.cover_url,
            average_rating=course.average_rating,
            reviews_count=course.reviews_count,
            lessons_count=course.lessons_count,
            price_coins=course.price_coins,
            is_public=course.is_public,
            is_ai_generated=course.is_ai_generated,
            progress_percent=enr.progress_percent if enr else 0.0,
        )

    return ProfileDashboardResponse(
        id=current_user.id,
        username=current_user.username,
        display_name=current_user.display_name,
        email=current_user.email,
        bio=current_user.bio,
        avatar_url=current_user.avatar_url,
        is_guest=current_user.is_guest,
        coins_balance=current_user.coins_balance,
        level_info=compute_level_info(current_user.xp_total),
        current_streak=current_user.current_streak,
        longest_streak=current_user.longest_streak,
        last_study_date=current_user.last_study_date,
        pending_mistakes_count=count_pending_mistakes(db, current_user.id),
        preferred_lang=current_user.preferred_lang,
        reminder_enabled=current_user.reminder_enabled,
        reminder_time=current_user.reminder_time,
        stats=ProfileStatsSummary(
            total_study_days=len(calendar_rows),
            total_lessons_completed=total_lessons,
            total_cards_reviewed=total_cards,
            total_mistakes_fixed=total_mistakes_fixed,
            total_minutes_spent=total_minutes,
            created_courses_count=len(created_courses_rows),
            enrolled_courses_count=len(enrolled_courses_rows),
            completed_courses_count=completed_courses_count,
            average_score_percent=average_score,
            bookmarked_courses_count=int(bookmarked_courses_count),
            mastered_words_count=int(mastered_words_count),
            created_folders_count=int(created_folders_count),
            created_modules_count=int(created_modules_count),
        ),
        achievements=achievements,
        heatmap=[build_heatmap_cell(d) for d in calendar_rows],
        created_courses=[_to_profile_course(c) for c in created_courses_rows],
        enrolled_courses=[_to_profile_course(c) for c in enrolled_courses_rows],
    )


@router.get("/profile/stats", response_model=ProfileDetailedStatsResponse)
def get_my_detailed_stats(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
    period: Literal["week", "month", "year"] = Query(default="week"),
) -> ProfileDetailedStatsResponse:
    today = datetime.now(timezone.utc).date()
    all_days = list(
        db.scalars(
            select(StudyActivityDay)
            .where(StudyActivityDay.user_id == current_user.id)
            .order_by(StudyActivityDay.study_date.desc())
            .limit(366)
        )
    )
    day_by_date: dict[date, StudyActivityDay] = {d.study_date: d for d in all_days}

    bars: list[StatsBarItem] = []
    if period == "week":
        start_date = today - timedelta(days=6)
        for offset in range(7):
            cur = start_date + timedelta(days=offset)
            row = day_by_date.get(cur)
            bars.append(
                StatsBarItem(
                    label=WEEKDAY_LABELS_RU[cur.weekday()],
                    date_key=cur.isoformat(),
                    minutes_spent=row.minutes_spent if row else 0,
                    lessons_completed=row.lessons_completed if row else 0,
                    cards_reviewed=row.cards_reviewed if row else 0,
                    xp_earned=row.xp_earned if row else 0,
                )
            )
        period_rows = [d for d in all_days if d.study_date >= start_date]
    elif period == "month":
        start_date = today - timedelta(days=29)
        for offset in range(30):
            cur = start_date + timedelta(days=offset)
            row = day_by_date.get(cur)
            bars.append(
                StatsBarItem(
                    label=cur.strftime("%d.%m"),
                    date_key=cur.isoformat(),
                    minutes_spent=row.minutes_spent if row else 0,
                    lessons_completed=row.lessons_completed if row else 0,
                    cards_reviewed=row.cards_reviewed if row else 0,
                    xp_earned=row.xp_earned if row else 0,
                )
            )
        period_rows = [d for d in all_days if d.study_date >= start_date]
    else:
        # Last 12 months
        month_buckets: dict[tuple[int, int], StatsBarItem] = {}
        ordered_keys: list[tuple[int, int]] = []
        y, m = today.year, today.month
        for _ in range(12):
            ordered_keys.append((y, m))
            m -= 1
            if m == 0:
                m = 12
                y -= 1
        ordered_keys.reverse()
        for ky, km in ordered_keys:
            month_buckets[(ky, km)] = StatsBarItem(
                label=MONTH_LABELS_RU[km - 1],
                date_key=f"{ky:04d}-{km:02d}",
            )
        cutoff = date(ordered_keys[0][0], ordered_keys[0][1], 1)
        period_rows = [d for d in all_days if d.study_date >= cutoff]
        for row in period_rows:
            bucket = month_buckets.get((row.study_date.year, row.study_date.month))
            if bucket is not None:
                bucket.minutes_spent += row.minutes_spent
                bucket.lessons_completed += row.lessons_completed
                bucket.cards_reviewed += row.cards_reviewed
                bucket.xp_earned += row.xp_earned
        bars = [month_buckets[k] for k in ordered_keys]

    completed_courses_count = int(
        db.scalar(
            select(func.count(CourseEnrollment.id)).where(
                CourseEnrollment.user_id == current_user.id,
                CourseEnrollment.is_completed.is_(True),
            )
        )
        or 0
    )
    mastered_words_count = int(
        db.scalar(
            select(func.count(UserTermProgress.id)).where(
                UserTermProgress.user_id == current_user.id,
                UserTermProgress.status == "mastered",
            )
        )
        or 0
    )

    return ProfileDetailedStatsResponse(
        period=period,
        total_minutes=sum(d.minutes_spent for d in period_rows),
        total_lessons=sum(d.lessons_completed for d in period_rows),
        completed_courses_count=completed_courses_count,
        mastered_words_count=mastered_words_count,
        average_score_percent=compute_average_score_percent(db, current_user.id),
        current_streak=current_user.current_streak,
        longest_streak=current_user.longest_streak,
        bars=bars,
        heatmap=[build_heatmap_cell(d) for d in all_days],
    )


@router.patch("/profile/me", response_model=UserSummaryResponse)
def update_my_profile(
    payload: ProfileUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> UserSummaryResponse:
    if payload.display_name is not None:
        current_user.display_name = payload.display_name.strip()
    if payload.username is not None:
        existing_username = db.scalar(
            select(User).where(User.username == payload.username, User.id != current_user.id)
        )
        if existing_username is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Пользователь с таким логином уже существует.",
            )
        current_user.username = payload.username
    if "email" in payload.model_fields_set:
        if payload.email is None:
            current_user.email = None
        else:
            existing_email = db.scalar(
                select(User).where(User.email == payload.email, User.id != current_user.id)
            )
            if existing_email is not None:
                raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="Этот email уже используется другим пользователем.",
                )
            current_user.email = payload.email
    if payload.bio is not None:
        current_user.bio = payload.bio.strip()
    if payload.avatar_url is not None:
        current_user.avatar_url = payload.avatar_url.strip() or None
    db.commit()
    db.refresh(current_user)
    return UserSummaryResponse.model_validate(current_user)


@router.patch("/profile/settings", response_model=UserSummaryResponse)
def update_my_settings(
    payload: UserSettingsUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> UserSummaryResponse:
    if payload.preferred_lang is not None:
        current_user.preferred_lang = payload.preferred_lang
    if payload.reminder_enabled is not None:
        current_user.reminder_enabled = payload.reminder_enabled
    if payload.reminder_time is not None:
        current_user.reminder_time = payload.reminder_time
    if payload.fcm_token is not None:
        current_user.fcm_token = payload.fcm_token.strip() or None
    db.commit()
    db.refresh(current_user)
    return UserSummaryResponse.model_validate(current_user)


@router.get("/wallet", response_model=WalletResponse)
def get_wallet(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> WalletResponse:
    txs = list(
        db.scalars(
            select(CoinTransaction)
            .where(CoinTransaction.user_id == current_user.id)
            .order_by(CoinTransaction.created_at.desc())
            .limit(30)
        )
    )
    return WalletResponse(
        coins_balance=current_user.coins_balance,
        added_coins=0,
        ai_course_cost_coins=settings.ai_course_generation_cost_coins,
        packs=WALLET_PACKS,
        recent_transactions=[CoinTransactionResponse.model_validate(t) for t in txs],
    )


@router.post("/wallet/purchase-simulated", response_model=WalletResponse)
def simulated_coin_purchase(
    payload: SimulatedPurchaseRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> WalletResponse:
    if payload.pack_id == "custom":
        amount = payload.custom_amount or 100
    else:
        amount = PACK_AMOUNTS[payload.pack_id]

    record_coin_transaction(
        db,
        current_user,
        amount=amount,
        tx_type="simulated_purchase",
        description=f"Пополнение игровой валюты (+{amount} монет, демо-покупка)",
    )
    db.commit()
    db.refresh(current_user)

    txs = list(
        db.scalars(
            select(CoinTransaction)
            .where(CoinTransaction.user_id == current_user.id)
            .order_by(CoinTransaction.created_at.desc())
            .limit(30)
        )
    )
    return WalletResponse(
        coins_balance=current_user.coins_balance,
        added_coins=amount,
        ai_course_cost_coins=settings.ai_course_generation_cost_coins,
        packs=WALLET_PACKS,
        recent_transactions=[CoinTransactionResponse.model_validate(t) for t in txs],
    )
