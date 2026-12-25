from datetime import datetime, timezone
from typing import Annotated, Literal
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user, get_optional_user
from app.models.course import (
    Course,
    CourseBookmark,
    CourseEnrollment,
    CourseModule,
    Lesson,
    LessonCompletion,
)
from app.models.quizlet import FlashcardTerm, Folder, StudyModule
from app.models.user import User
from app.schemas.courses import (
    BookmarkToggleResponse,
    ContinueLearningItem,
    CourseCardResponse,
    CourseCreateRequest,
    CourseDetailResponse,
    CourseModuleResponse,
    CourseOfflineBundleResponse,
    CoursesFeedResponse,
    CourseStructureUpdateRequest,
    CourseUpdateRequest,
    LessonCompleteRequest,
    LessonCompleteResponse,
    LessonCreateRequest,
    LessonExampleSchema,
    LessonKeyTermSchema,
    LessonResponse,
    LessonSummaryItem,
    LessonUpdateRequest,
    QuizQuestionSchema,
    SaveLessonTermsToModuleRequest,
)
from app.schemas.quizlet import ModuleDetailResponse, TermResponse
from app.services.gamification import (
    award_user_xp,
    compute_module_mastery,
    count_pending_mistakes,
    record_coin_transaction,
    record_lesson_mistakes,
    record_study_activity,
    sync_user_achievements,
)

router = APIRouter(prefix="/courses", tags=["Courses & Lessons"])


def _ensure_course_visible(course: Course | None, user: User | None) -> Course:
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    is_author = user is not None and course.author_id == user.id
    if course.is_draft and not is_author:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Этот курс находится в черновике.")
    if not course.is_public and not is_author:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Этот курс является приватным.")
    return course


def _build_course_card(
    course: Course,
    enrollment: CourseEnrollment | None = None,
    is_bookmarked: bool = False,
) -> CourseCardResponse:
    author = course.author
    return CourseCardResponse(
        id=course.id,
        author_id=course.author_id,
        author_name=author.display_name if author else "Unknown",
        author_avatar_url=author.avatar_url if author else None,
        title=course.title,
        description=course.description,
        cover_url=course.cover_url,
        category=course.category,
        tags=course.tags or [],
        difficulty=course.difficulty,
        is_public=course.is_public,
        is_draft=course.is_draft,
        price_coins=course.price_coins,
        is_ai_generated=course.is_ai_generated,
        average_rating=round(course.average_rating, 2),
        reviews_count=course.reviews_count,
        lessons_count=course.lessons_count,
        enrolled_count=course.enrolled_count,
        is_enrolled=enrollment is not None,
        is_bookmarked=is_bookmarked,
        progress_percent=enrollment.progress_percent if enrollment else 0.0,
        created_at=course.created_at,
    )


def _build_module_responses(course: Course) -> list[CourseModuleResponse]:
    lessons_by_mod: dict[str, list[Lesson]] = {}
    for les in course.lessons:
        if les.module_id:
            lessons_by_mod.setdefault(les.module_id, []).append(les)

    return [
        CourseModuleResponse(
            id=mod.id,
            course_id=mod.course_id,
            title=mod.title,
            order_index=mod.order_index,
            lessons_count=len(lessons_by_mod.get(mod.id, [])),
            estimated_minutes=sum(l.estimated_minutes for l in lessons_by_mod.get(mod.id, [])),
        )
        for mod in course.modules
    ]


def _build_lesson_response(lesson: Lesson, is_completed: bool = False) -> LessonResponse:
    return LessonResponse(
        id=lesson.id,
        course_id=lesson.course_id,
        module_id=lesson.module_id,
        order_index=lesson.order_index,
        title=lesson.title,
        lesson_type=lesson.lesson_type,
        estimated_minutes=lesson.estimated_minutes,
        theory_markdown=lesson.theory_markdown,
        video_url=lesson.video_url,
        image_urls=lesson.image_urls or [],
        examples=[LessonExampleSchema.model_validate(ex) for ex in (lesson.examples or [])],
        quizzes=[QuizQuestionSchema.model_validate(q) for q in (lesson.quizzes or [])],
        key_terms=[LessonKeyTermSchema.model_validate(kt) for kt in (lesson.key_terms or [])],
        reward_coins=lesson.reward_coins,
        is_completed=is_completed,
        created_at=lesson.created_at,
    )


def _resolve_continue_item(db: Session, user: User | None) -> ContinueLearningItem | None:
    if user is None:
        return None

    if user.last_active_type == "module" and user.last_active_id:
        module = db.get(StudyModule, user.last_active_id)
        if module is not None and (module.is_public or module.owner_id == user.id):
            mastery = compute_module_mastery(db, module, user)
            return ContinueLearningItem(
                item_type="module",
                id=module.id,
                title=module.title,
                subtitle=f"Выучено {mastery.mastered_count} из {module.terms_count} слов",
                cover_url=None,
                progress_percent=mastery.mastered_percent,
                next_lesson_id=None,
            )

    course: Course | None = None
    enrollment: CourseEnrollment | None = None
    if user.last_active_type == "course" and user.last_active_id:
        course = db.scalar(
            select(Course).options(joinedload(Course.lessons)).where(Course.id == user.last_active_id)
        )
        if course is not None:
            enrollment = db.scalar(
                select(CourseEnrollment).where(
                    CourseEnrollment.user_id == user.id,
                    CourseEnrollment.course_id == course.id,
                )
            )

    if course is None:
        enrollment = db.scalar(
            select(CourseEnrollment)
            .where(CourseEnrollment.user_id == user.id)
            .order_by(CourseEnrollment.last_accessed_at.desc())
            .limit(1)
        )
        if enrollment is not None:
            course = db.scalar(
                select(Course).options(joinedload(Course.lessons)).where(Course.id == enrollment.course_id)
            )

    if course is None:
        return None

    completed_ids = set(
        db.scalars(
            select(LessonCompletion.lesson_id).where(
                LessonCompletion.user_id == user.id,
                LessonCompletion.course_id == course.id,
            )
        )
    )
    next_lesson = next((les for les in course.lessons if les.id not in completed_ids), None)
    if next_lesson is None and course.lessons:
        next_lesson = course.lessons[0]

    done_cnt = len(completed_ids)
    return ContinueLearningItem(
        item_type="course",
        id=course.id,
        title=course.title,
        subtitle=(
            f"Урок: {next_lesson.title}"
            if next_lesson is not None
            else f"Пройдено {done_cnt} из {course.lessons_count} занятий"
        ),
        cover_url=course.cover_url,
        progress_percent=enrollment.progress_percent if enrollment else 0.0,
        next_lesson_id=next_lesson.id if next_lesson else None,
    )


@router.get("", response_model=CoursesFeedResponse)
def list_courses(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
    q: str | None = Query(default=None, max_length=120),
    category: str | None = Query(default=None, max_length=80),
    difficulty: str | None = Query(default=None, max_length=32),
    sort: Literal["newest", "top", "free"] = "newest",
    mine_only: bool = False,
    bookmarked: bool = False,
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> CoursesFeedResponse:
    if mine_only:
        if current_user is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Требуется авторизация.")
        visibility_filter = Course.author_id == current_user.id
    elif bookmarked:
        if current_user is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Требуется авторизация.")
        visibility_filter = or_(
            (Course.is_public.is_(True) & Course.is_draft.is_(False)),
            Course.author_id == current_user.id,
        )
    elif current_user is not None:
        visibility_filter = or_(
            (Course.is_public.is_(True) & Course.is_draft.is_(False)),
            Course.author_id == current_user.id,
        )
    else:
        visibility_filter = Course.is_public.is_(True) & Course.is_draft.is_(False)

    stmt = select(Course).options(joinedload(Course.author)).where(visibility_filter)
    count_stmt = select(func.count(Course.id)).where(visibility_filter)

    if bookmarked and current_user is not None:
        stmt = stmt.join(
            CourseBookmark,
            (CourseBookmark.course_id == Course.id) & (CourseBookmark.user_id == current_user.id),
        )
        count_stmt = count_stmt.join(
            CourseBookmark,
            (CourseBookmark.course_id == Course.id) & (CourseBookmark.user_id == current_user.id),
        )

    if q and q.strip():
        pattern = f"%{q.strip()}%"
        search_cond = or_(
            Course.title.ilike(pattern),
            Course.description.ilike(pattern),
            Course.category.ilike(pattern),
        )
        stmt = stmt.where(search_cond)
        count_stmt = count_stmt.where(search_cond)

    if category and category.strip():
        stmt = stmt.where(Course.category == category.strip())
        count_stmt = count_stmt.where(Course.category == category.strip())

    if difficulty and difficulty.strip():
        stmt = stmt.where(Course.difficulty == difficulty.strip())
        count_stmt = count_stmt.where(Course.difficulty == difficulty.strip())

    if sort == "free":
        stmt = stmt.where(Course.price_coins == 0).order_by(
            Course.average_rating.desc(), Course.created_at.desc()
        )
        count_stmt = count_stmt.where(Course.price_coins == 0)
    elif sort == "top":
        stmt = stmt.order_by(
            Course.average_rating.desc(),
            Course.reviews_count.desc(),
            Course.created_at.desc(),
        )
    elif bookmarked:
        stmt = stmt.order_by(CourseBookmark.created_at.desc())
    else:
        stmt = stmt.order_by(Course.created_at.desc())

    total = int(db.scalar(count_stmt) or 0)
    courses = list(db.scalars(stmt.offset(offset).limit(limit)).unique())

    top_stmt = (
        select(Course)
        .options(joinedload(Course.author))
        .where(Course.is_public.is_(True), Course.is_draft.is_(False))
        .order_by(Course.average_rating.desc(), Course.reviews_count.desc(), Course.created_at.desc())
        .limit(5)
    )
    top_courses_rows = list(db.scalars(top_stmt).unique())

    enrollment_map: dict[str, CourseEnrollment] = {}
    bookmarked_ids: set[str] = set()
    pending_mistakes = 0
    if current_user is not None:
        pending_mistakes = count_pending_mistakes(db, current_user.id)
        all_ids = {c.id for c in courses} | {c.id for c in top_courses_rows}
        if all_ids:
            enr_rows = db.scalars(
                select(CourseEnrollment).where(
                    CourseEnrollment.user_id == current_user.id,
                    CourseEnrollment.course_id.in_(all_ids),
                )
            )
            enrollment_map = {e.course_id: e for e in enr_rows}
            bookmarked_ids = set(
                db.scalars(
                    select(CourseBookmark.course_id).where(
                        CourseBookmark.user_id == current_user.id,
                        CourseBookmark.course_id.in_(all_ids),
                    )
                )
            )

    return CoursesFeedResponse(
        continue_item=_resolve_continue_item(db, current_user),
        pending_mistakes_count=pending_mistakes,
        top_courses=[
            _build_course_card(c, enrollment_map.get(c.id), is_bookmarked=(c.id in bookmarked_ids))
            for c in top_courses_rows
        ],
        items=[
            _build_course_card(c, enrollment_map.get(c.id), is_bookmarked=(c.id in bookmarked_ids))
            for c in courses
        ],
        total=total,
    )


@router.post("/{course_id}/bookmark", response_model=BookmarkToggleResponse)
def bookmark_course(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> BookmarkToggleResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    existing = db.scalar(
        select(CourseBookmark).where(
            CourseBookmark.user_id == current_user.id,
            CourseBookmark.course_id == course.id,
        )
    )
    if existing is None:
        db.add(CourseBookmark(user_id=current_user.id, course_id=course.id))
        db.commit()
    return BookmarkToggleResponse(course_id=course.id, is_bookmarked=True)


@router.delete("/{course_id}/bookmark", response_model=BookmarkToggleResponse)
def unbookmark_course(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> BookmarkToggleResponse:
    existing = db.scalar(
        select(CourseBookmark).where(
            CourseBookmark.user_id == current_user.id,
            CourseBookmark.course_id == course_id,
        )
    )
    if existing is not None:
        db.delete(existing)
        db.commit()
    return BookmarkToggleResponse(course_id=course_id, is_bookmarked=False)


def create_course_with_lessons(
    db: Session,
    author: User,
    payload: CourseCreateRequest,
) -> Course:
    course = Course(
        author_id=author.id,
        title=payload.title.strip(),
        description=payload.description.strip(),
        cover_url=payload.cover_url,
        category=payload.category.strip() or "General",
        tags=payload.tags,
        difficulty=payload.difficulty,
        is_public=payload.is_public,
        is_draft=payload.is_draft,
        price_coins=payload.price_coins,
        is_ai_generated=payload.is_ai_generated,
        lessons_count=0,
        enrolled_count=1,
    )
    db.add(course)
    db.flush()

    total_lessons = 0
    for mod_idx, mod_in in enumerate(payload.modules, start=1):
        mod_row = CourseModule(
            course_id=course.id,
            title=mod_in.title.strip(),
            order_index=mod_in.order_index or mod_idx,
        )
        db.add(mod_row)
        db.flush()
        for lesson_in in mod_in.lessons:
            total_lessons += 1
            db.add(
                Lesson(
                    course_id=course.id,
                    module_id=mod_row.id,
                    order_index=lesson_in.order_index or total_lessons,
                    title=lesson_in.title.strip(),
                    lesson_type=lesson_in.lesson_type,
                    estimated_minutes=lesson_in.estimated_minutes,
                    theory_markdown=lesson_in.theory_markdown,
                    video_url=lesson_in.video_url,
                    image_urls=lesson_in.image_urls,
                    examples=[ex.model_dump() for ex in lesson_in.examples],
                    quizzes=[q.model_dump() for q in lesson_in.quizzes],
                    key_terms=[kt.model_dump() for kt in lesson_in.key_terms],
                    reward_coins=lesson_in.reward_coins,
                )
            )

    for lesson_in in payload.lessons:
        total_lessons += 1
        db.add(
            Lesson(
                course_id=course.id,
                module_id=lesson_in.module_id,
                order_index=lesson_in.order_index or total_lessons,
                title=lesson_in.title.strip(),
                lesson_type=lesson_in.lesson_type,
                estimated_minutes=lesson_in.estimated_minutes,
                theory_markdown=lesson_in.theory_markdown,
                video_url=lesson_in.video_url,
                image_urls=lesson_in.image_urls,
                examples=[ex.model_dump() for ex in lesson_in.examples],
                quizzes=[q.model_dump() for q in lesson_in.quizzes],
                key_terms=[kt.model_dump() for kt in lesson_in.key_terms],
                reward_coins=lesson_in.reward_coins,
            )
        )

    course.lessons_count = total_lessons

    db.add(
        CourseEnrollment(
            user_id=author.id,
            course_id=course.id,
            purchased_price=0,
            completed_lessons_count=0,
            progress_percent=0.0,
            is_completed=False,
        )
    )
    author.last_active_type = "course"
    author.last_active_id = course.id
    db.commit()
    return db.scalar(
        select(Course)
        .options(joinedload(Course.author), joinedload(Course.modules), joinedload(Course.lessons))
        .where(Course.id == course.id)
    )


def _build_course_detail_response(
    db: Session,
    course: Course,
    current_user: User | None,
    enrollment: CourseEnrollment | None,
    completed_lesson_ids: set[str],
) -> CourseDetailResponse:
    is_bookmarked = False
    if current_user is not None:
        is_bookmarked = (
            db.scalar(
                select(CourseBookmark.id).where(
                    CourseBookmark.user_id == current_user.id,
                    CourseBookmark.course_id == course.id,
                )
            )
            is not None
        )
    card = _build_course_card(course, enrollment, is_bookmarked=is_bookmarked)
    return CourseDetailResponse(
        **card.model_dump(),
        modules=_build_module_responses(course),
        lessons=[
            LessonSummaryItem(
                id=les.id,
                module_id=les.module_id,
                order_index=les.order_index,
                title=les.title,
                lesson_type=les.lesson_type,
                estimated_minutes=les.estimated_minutes,
                reward_coins=les.reward_coins,
                quizzes_count=len(les.quizzes or []),
                key_terms_count=len(les.key_terms or []),
                has_video=bool(les.video_url and les.video_url.strip()),
                is_completed=les.id in completed_lesson_ids,
            )
            for les in course.lessons
        ],
    )


@router.post("", response_model=CourseDetailResponse, status_code=status.HTTP_201_CREATED)
def create_course(
    payload: CourseCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> CourseDetailResponse:
    course = create_course_with_lessons(db, current_user, payload)
    enrollment = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == current_user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    return _build_course_detail_response(db, course, current_user, enrollment, set())


@router.get("/{course_id}", response_model=CourseDetailResponse)
def get_course_detail(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> CourseDetailResponse:
    course = db.scalar(
        select(Course)
        .options(joinedload(Course.author), joinedload(Course.modules), joinedload(Course.lessons))
        .where(Course.id == course_id)
    )
    course = _ensure_course_visible(course, current_user)

    enrollment: CourseEnrollment | None = None
    completed_lesson_ids: set[str] = set()
    if current_user is not None:
        enrollment = db.scalar(
            select(CourseEnrollment).where(
                CourseEnrollment.user_id == current_user.id,
                CourseEnrollment.course_id == course.id,
            )
        )
        completed_lesson_ids = set(
            db.scalars(
                select(LessonCompletion.lesson_id).where(
                    LessonCompletion.user_id == current_user.id,
                    LessonCompletion.course_id == course.id,
                )
            )
        )
        if enrollment is not None:
            current_user.last_active_type = "course"
            current_user.last_active_id = course.id
            db.commit()

    return _build_course_detail_response(db, course, current_user, enrollment, completed_lesson_ids)


@router.put("/{course_id}/structure", response_model=CourseDetailResponse)
def update_course_structure(
    course_id: str,
    payload: CourseStructureUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> CourseDetailResponse:
    """Reconciles course modules and drag-and-drop lesson ordering."""
    course = db.scalar(
        select(Course)
        .options(joinedload(Course.author), joinedload(Course.modules), joinedload(Course.lessons))
        .where(Course.id == course_id)
    )
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать структуру может только автор.")

    existing_mods = {m.id: m for m in course.modules}
    keep_mod_ids: set[str] = set()
    mods_by_index: dict[int, CourseModule] = {}

    for idx, mod_in in enumerate(payload.modules):
        if mod_in.id and mod_in.id in existing_mods:
            mod_row = existing_mods[mod_in.id]
            mod_row.title = mod_in.title.strip()
            mod_row.order_index = mod_in.order_index
        else:
            mod_row = CourseModule(
                course_id=course.id,
                title=mod_in.title.strip(),
                order_index=mod_in.order_index,
            )
            db.add(mod_row)
            db.flush()
        keep_mod_ids.add(mod_row.id)
        mods_by_index[idx] = mod_row

    for mod_id, mod_row in existing_mods.items():
        if mod_id not in keep_mod_ids:
            db.delete(mod_row)
    db.flush()

    lessons_by_id = {les.id: les for les in course.lessons}
    for ord_in in payload.lesson_orders:
        les = lessons_by_id.get(ord_in.lesson_id)
        if les is None:
            continue
        target_mod_id: str | None = None
        if ord_in.module_temp_index is not None and ord_in.module_temp_index in mods_by_index:
            target_mod_id = mods_by_index[ord_in.module_temp_index].id
        elif ord_in.module_id and ord_in.module_id in keep_mod_ids:
            target_mod_id = ord_in.module_id
        les.module_id = target_mod_id
        les.order_index = ord_in.order_index

    course.lessons_count = len(course.lessons)
    db.commit()

    course = db.scalar(
        select(Course)
        .options(joinedload(Course.author), joinedload(Course.modules), joinedload(Course.lessons))
        .where(Course.id == course.id)
    )
    enrollment = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == current_user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    return _build_course_detail_response(db, course, current_user, enrollment, set())


@router.patch("/{course_id}", response_model=CourseCardResponse)
def update_course(
    course_id: str,
    payload: CourseUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> CourseCardResponse:
    course = db.scalar(select(Course).options(joinedload(Course.author)).where(Course.id == course_id))
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать курс может только автор.")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(course, field, value.strip() if isinstance(value, str) else value)

    db.commit()
    db.refresh(course)
    enrollment = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == current_user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    return _build_course_card(course, enrollment)


@router.delete("/{course_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_course(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    course = db.get(Course, course_id)
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Удалить курс может только автор.")
    db.delete(course)
    db.commit()


@router.post("/{course_id}/enroll", response_model=CourseCardResponse)
def enroll_in_course(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> CourseCardResponse:
    course = db.scalar(select(Course).options(joinedload(Course.author)).where(Course.id == course_id))
    course = _ensure_course_visible(course, current_user)

    existing = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == current_user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    if existing is not None:
        current_user.last_active_type = "course"
        current_user.last_active_id = course.id
        db.commit()
        return _build_course_card(course, existing)

    paid = 0
    if course.price_coins > 0 and course.author_id != current_user.id:
        record_coin_transaction(
            db,
            current_user,
            amount=-course.price_coins,
            tx_type="course_purchase",
            description=f"Покупка доступа к курсу «{course.title}»",
        )
        paid = course.price_coins
        if course.author is not None:
            record_coin_transaction(
                db,
                course.author,
                amount=course.price_coins,
                tx_type="course_sale",
                description=f"Покупка вашего курса «{course.title}» пользователем {current_user.username}",
            )

    enrollment = CourseEnrollment(
        user_id=current_user.id,
        course_id=course.id,
        purchased_price=paid,
        completed_lessons_count=0,
        progress_percent=0.0,
        is_completed=False,
    )
    db.add(enrollment)
    course.enrolled_count += 1
    current_user.last_active_type = "course"
    current_user.last_active_id = course.id
    db.commit()
    db.refresh(enrollment)
    return _build_course_card(course, enrollment)


def _check_paid_course_access(db: Session, course: Course, user: User | None) -> None:
    if course.price_coins <= 0:
        return
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Войдите и разблокируйте платный курс за игровую валюту.",
        )
    if course.author_id == user.id:
        return
    enrolled = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    if enrolled is None:
        raise HTTPException(
            status_code=status.HTTP_402_PAYMENT_REQUIRED,
            detail=f"Курс стоит {course.price_coins} монет. Сначала приобретите доступ.",
        )


def _recalculate_enrollment_progress(db: Session, user_id: str, course: Course) -> CourseEnrollment:
    enrollment = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == user_id,
            CourseEnrollment.course_id == course.id,
        )
    )
    if enrollment is None:
        enrollment = CourseEnrollment(
            user_id=user_id,
            course_id=course.id,
            purchased_price=0,
        )
        db.add(enrollment)
        db.flush()

    completed_count = int(
        db.scalar(
            select(func.count(LessonCompletion.id)).where(
                LessonCompletion.user_id == user_id,
                LessonCompletion.course_id == course.id,
            )
        )
        or 0
    )
    enrollment.completed_lessons_count = completed_count
    if course.lessons_count > 0:
        enrollment.progress_percent = round(min(100.0, (completed_count / course.lessons_count) * 100.0), 1)
        enrollment.is_completed = completed_count >= course.lessons_count
    else:
        enrollment.progress_percent = 0.0
        enrollment.is_completed = False
    return enrollment


@router.post("/{course_id}/lessons", response_model=LessonResponse, status_code=status.HTTP_201_CREATED)
def add_lesson_to_course(
    course_id: str,
    payload: LessonCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> LessonResponse:
    course = db.get(Course, course_id)
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Добавлять уроки может только автор курса.")

    if payload.module_id:
        mod = db.scalar(
            select(CourseModule).where(CourseModule.id == payload.module_id, CourseModule.course_id == course.id)
        )
        if mod is None:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Указанный модуль не принадлежит курсу.")

    next_order = payload.order_index or (course.lessons_count + 1)
    lesson = Lesson(
        course_id=course.id,
        module_id=payload.module_id,
        order_index=next_order,
        title=payload.title.strip(),
        lesson_type=payload.lesson_type,
        estimated_minutes=payload.estimated_minutes,
        theory_markdown=payload.theory_markdown,
        video_url=payload.video_url,
        image_urls=payload.image_urls,
        examples=[ex.model_dump() for ex in payload.examples],
        quizzes=[q.model_dump() for q in payload.quizzes],
        key_terms=[kt.model_dump() for kt in payload.key_terms],
        reward_coins=payload.reward_coins,
    )
    db.add(lesson)
    course.lessons_count += 1
    db.commit()
    db.refresh(lesson)
    return _build_lesson_response(lesson, is_completed=False)


@router.get("/{course_id}/lessons/{lesson_id}", response_model=LessonResponse)
def get_lesson_detail(
    course_id: str,
    lesson_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> LessonResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    _check_paid_course_access(db, course, current_user)

    lesson = db.scalar(select(Lesson).where(Lesson.id == lesson_id, Lesson.course_id == course.id))
    if lesson is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Занятие не найдено.")

    is_done = False
    if current_user is not None:
        current_user.last_active_type = "course"
        current_user.last_active_id = course.id
        is_done = (
            db.scalar(
                select(LessonCompletion.id).where(
                    LessonCompletion.user_id == current_user.id,
                    LessonCompletion.lesson_id == lesson.id,
                )
            )
            is not None
        )
        db.commit()

    return _build_lesson_response(lesson, is_completed=is_done)


@router.patch("/{course_id}/lessons/{lesson_id}", response_model=LessonResponse)
def update_lesson(
    course_id: str,
    lesson_id: str,
    payload: LessonUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> LessonResponse:
    course = db.get(Course, course_id)
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать уроки может только автор.")

    lesson = db.scalar(select(Lesson).where(Lesson.id == lesson_id, Lesson.course_id == course.id))
    if lesson is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Занятие не найдено.")

    updates = payload.model_dump(exclude_unset=True)
    if "module_id" in updates and updates["module_id"] is not None:
        mod = db.scalar(
            select(CourseModule).where(
                CourseModule.id == updates["module_id"],
                CourseModule.course_id == course.id,
            )
        )
        if mod is None:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Указанный модуль не принадлежит курсу.")
    if "examples" in updates and payload.examples is not None:
        updates["examples"] = [ex.model_dump() for ex in payload.examples]
    if "quizzes" in updates and payload.quizzes is not None:
        updates["quizzes"] = [q.model_dump() for q in payload.quizzes]
    if "key_terms" in updates and payload.key_terms is not None:
        updates["key_terms"] = [kt.model_dump() for kt in payload.key_terms]
    for field, value in updates.items():
        setattr(lesson, field, value.strip() if isinstance(value, str) and field == "title" else value)

    db.commit()
    db.refresh(lesson)
    return _build_lesson_response(lesson, is_completed=False)


@router.delete("/{course_id}/lessons/{lesson_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_lesson(
    course_id: str,
    lesson_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    course = db.get(Course, course_id)
    if course is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Курс не найден.")
    if course.author_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Удалять уроки может только автор.")

    lesson = db.scalar(select(Lesson).where(Lesson.id == lesson_id, Lesson.course_id == course.id))
    if lesson is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Занятие не найдено.")

    db.delete(lesson)
    course.lessons_count = max(0, course.lessons_count - 1)
    db.commit()


@router.post("/{course_id}/lessons/{lesson_id}/complete", response_model=LessonCompleteResponse)
def complete_lesson(
    course_id: str,
    lesson_id: str,
    payload: LessonCompleteRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> LessonCompleteResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    _check_paid_course_access(db, course, current_user)

    lesson = db.scalar(select(Lesson).where(Lesson.id == lesson_id, Lesson.course_id == course.id))
    if lesson is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Занятие не найдено.")

    completion = db.scalar(
        select(LessonCompletion).where(
            LessonCompletion.user_id == current_user.id,
            LessonCompletion.lesson_id == lesson.id,
        )
    )
    first_time = completion is None
    coins_awarded = 0
    xp_awarded = settings.lesson_completion_xp if first_time else 5

    if first_time:
        completion = LessonCompletion(
            user_id=current_user.id,
            course_id=course.id,
            lesson_id=lesson.id,
            score=payload.score,
            max_score=payload.max_score,
            time_spent_seconds=payload.time_spent_seconds,
        )
        db.add(completion)
        db.flush()
        if lesson.reward_coins > 0:
            coins_awarded = lesson.reward_coins
            record_coin_transaction(
                db,
                current_user,
                amount=coins_awarded,
                tx_type="lesson_reward",
                description=f"Завершение урока «{lesson.title}»",
            )
    else:
        completion.score = max(completion.score, payload.score)
        completion.max_score = max(completion.max_score, payload.max_score)

    level_info, leveled_up = award_user_xp(current_user, xp_awarded)
    mistakes_recorded = record_lesson_mistakes(
        db,
        user_id=current_user.id,
        course_id=course.id,
        lesson_id=lesson.id,
        mistakes=payload.mistakes,
    )

    today = datetime.now(timezone.utc).date()
    streak_updated_today = current_user.last_study_date != today

    minutes_spent = max(1, round(payload.time_spent_seconds / 60))
    streak_bonus = record_study_activity(
        db,
        current_user,
        lessons_delta=1 if first_time else 0,
        minutes_delta=minutes_spent,
        xp_earned_delta=xp_awarded,
        coins_earned_delta=coins_awarded,
    )
    current_user.last_active_type = "course"
    current_user.last_active_id = course.id
    enrollment = _recalculate_enrollment_progress(db, current_user.id, course)
    db.flush()
    _, unlocked_achievements = sync_user_achievements(db, current_user)

    db.commit()
    db.refresh(current_user)
    db.refresh(enrollment)

    accuracy_percent = (
        round(min(100.0, (payload.score / payload.max_score) * 100.0), 1)
        if payload.max_score > 0
        else 100.0
    )

    return LessonCompleteResponse(
        lesson_id=lesson.id,
        course_id=course.id,
        first_time_completed=first_time,
        xp_awarded=xp_awarded,
        new_xp_total=level_info.xp_total,
        level=level_info.level,
        leveled_up=leveled_up,
        rank_code=level_info.rank_code,
        rank_title=level_info.rank_title,
        coins_awarded=coins_awarded,
        streak_bonus_awarded=streak_bonus,
        new_coins_balance=current_user.coins_balance,
        current_streak=current_user.current_streak,
        course_progress_percent=enrollment.progress_percent,
        course_completed=enrollment.is_completed,
        accuracy_percent=accuracy_percent,
        streak_updated_today=streak_updated_today,
        unlocked_achievements=unlocked_achievements,
        mistakes_recorded=mistakes_recorded,
        available_key_terms_count=len(lesson.key_terms or []),
    )


@router.post(
    "/{course_id}/lessons/{lesson_id}/save-terms-to-module",
    response_model=ModuleDetailResponse,
    status_code=status.HTTP_201_CREATED,
)
def save_lesson_terms_to_quizlet_module(
    course_id: str,
    lesson_id: str,
    payload: SaveLessonTermsToModuleRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ModuleDetailResponse:
    """v9 Stepik x Quizlet bridge: exports lesson key_terms directly into a Quizlet flashcard module."""
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    _check_paid_course_access(db, course, current_user)

    lesson = db.scalar(select(Lesson).where(Lesson.id == lesson_id, Lesson.course_id == course.id))
    if lesson is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Занятие не найдено.")

    terms_to_save = payload.terms
    if terms_to_save is None:
        terms_to_save = [LessonKeyTermSchema.model_validate(kt) for kt in (lesson.key_terms or [])]
    if not terms_to_save:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="В этом занятии нет терминов для сохранения в карточки.",
        )

    if payload.target_module_id:
        module = db.scalar(
            select(StudyModule)
            .options(joinedload(StudyModule.terms))
            .where(StudyModule.id == payload.target_module_id)
        )
        if module is None or module.owner_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Целевой модуль не найден или принадлежит другому пользователю.",
            )
    else:
        if payload.folder_id:
            folder = db.get(Folder, payload.folder_id)
            if folder is None or folder.owner_id != current_user.id:
                raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Некорректная папка.")
        module = StudyModule(
            owner_id=current_user.id,
            folder_id=payload.folder_id,
            title=(payload.new_module_title or f"Термины: {lesson.title}")[:200],
            description=f"Сохранено из курса «{course.title}» — занятие «{lesson.title}»",
            is_public=payload.is_public,
            terms_count=0,
        )
        db.add(module)
        db.flush()

    start_idx = module.terms_count + 1
    for offset_idx, kt in enumerate(terms_to_save):
        db.add(
            FlashcardTerm(
                module_id=module.id,
                term=kt.term.strip(),
                definition=kt.definition.strip(),
                order_index=start_idx + offset_idx,
            )
        )

    db.flush()
    module.terms_count = int(
        db.scalar(select(func.count(FlashcardTerm.id)).where(FlashcardTerm.module_id == module.id)) or 0
    )
    db.commit()

    module = db.scalar(
        select(StudyModule)
        .options(joinedload(StudyModule.owner), joinedload(StudyModule.terms))
        .where(StudyModule.id == module.id)
    )
    return ModuleDetailResponse(
        id=module.id,
        owner_id=module.owner_id,
        owner_name=current_user.display_name,
        folder_id=module.folder_id,
        title=module.title,
        description=module.description,
        is_public=module.is_public,
        terms_count=module.terms_count,
        favorites_count=0,
        mastery=compute_module_mastery(db, module, current_user),
        created_at=module.created_at,
        terms=[
            TermResponse(
                id=t.id,
                module_id=t.module_id,
                term=t.term,
                definition=t.definition,
                image_url=t.image_url,
                order_index=t.order_index,
                is_favorite=False,
                mastery_status="new",
                created_at=t.created_at,
            )
            for t in module.terms
        ],
    )


@router.get("/{course_id}/offline-bundle", response_model=CourseOfflineBundleResponse)
def download_course_offline_bundle(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> CourseOfflineBundleResponse:
    course = db.scalar(
        select(Course)
        .options(joinedload(Course.author), joinedload(Course.modules), joinedload(Course.lessons))
        .where(Course.id == course_id)
    )
    course = _ensure_course_visible(course, current_user)
    _check_paid_course_access(db, course, current_user)

    enrollment: CourseEnrollment | None = None
    completed_ids: set[str] = set()
    is_bookmarked = False
    if current_user is not None:
        enrollment = db.scalar(
            select(CourseEnrollment).where(
                CourseEnrollment.user_id == current_user.id,
                CourseEnrollment.course_id == course.id,
            )
        )
        completed_ids = set(
            db.scalars(
                select(LessonCompletion.lesson_id).where(
                    LessonCompletion.user_id == current_user.id,
                    LessonCompletion.course_id == course.id,
                )
            )
        )
        is_bookmarked = (
            db.scalar(
                select(CourseBookmark.id).where(
                    CourseBookmark.user_id == current_user.id,
                    CourseBookmark.course_id == course.id,
                )
            )
            is not None
        )

    card = _build_course_card(course, enrollment, is_bookmarked=is_bookmarked)
    return CourseOfflineBundleResponse(
        **card.model_dump(),
        modules=_build_module_responses(course),
        lessons=[_build_lesson_response(les, is_completed=les.id in completed_ids) for les in course.lessons],
    )
