from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session, joinedload

from app.core.database import get_db
from app.core.deps import get_current_user, get_optional_user
from app.models.course import Course, CourseReview
from app.models.user import User
from app.routers.courses import _ensure_course_visible
from app.schemas.reviews import (
    CourseReviewsListResponse,
    ReviewCreateRequest,
    ReviewItemResponse,
    ReviewMutationResponse,
)

router = APIRouter(prefix="/courses/{course_id}/reviews", tags=["Course Reviews (v8)"])


def _recalculate_course_rating(db: Session, course: Course) -> None:
    row = db.execute(
        select(
            func.count(CourseReview.id),
            func.coalesce(func.avg(CourseReview.rating), 0.0),
        ).where(CourseReview.course_id == course.id)
    ).one()
    course.reviews_count = int(row[0] or 0)
    course.average_rating = round(float(row[1] or 0.0), 2)


@router.get("", response_model=CourseReviewsListResponse)
def list_course_reviews(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> CourseReviewsListResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)

    reviews = list(
        db.scalars(
            select(CourseReview)
            .options(joinedload(CourseReview.user))
            .where(CourseReview.course_id == course.id)
            .order_by(CourseReview.created_at.desc())
        ).unique()
    )

    return CourseReviewsListResponse(
        average_rating=round(course.average_rating, 2),
        reviews_count=course.reviews_count,
        items=[
            ReviewItemResponse(
                id=rev.id,
                user_id=rev.user_id,
                user_name=rev.user.display_name if rev.user else "User",
                avatar_url=rev.user.avatar_url if rev.user else None,
                rating=rev.rating,
                comment=rev.comment,
                created_at=rev.created_at,
            )
            for rev in reviews
        ],
    )


@router.post("", response_model=ReviewMutationResponse, status_code=status.HTTP_201_CREATED)
def create_or_upsert_course_review(
    course_id: str,
    payload: ReviewCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ReviewMutationResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)

    review = db.scalar(
        select(CourseReview).where(
            CourseReview.course_id == course.id,
            CourseReview.user_id == current_user.id,
        )
    )
    if review is None:
        review = CourseReview(
            course_id=course.id,
            user_id=current_user.id,
            rating=payload.rating,
            comment=payload.comment.strip(),
        )
        db.add(review)
    else:
        review.rating = payload.rating
        review.comment = payload.comment.strip()

    db.flush()
    _recalculate_course_rating(db, course)
    db.commit()
    db.refresh(course)

    return ReviewMutationResponse(
        id=review.id,
        average_rating=round(course.average_rating, 2),
        reviews_count=course.reviews_count,
    )


@router.put("/me", response_model=ReviewMutationResponse)
def update_my_course_review(
    course_id: str,
    payload: ReviewCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ReviewMutationResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    review = db.scalar(
        select(CourseReview).where(
            CourseReview.course_id == course.id,
            CourseReview.user_id == current_user.id,
        )
    )
    if review is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Ваш отзыв ещё не создан.")

    review.rating = payload.rating
    review.comment = payload.comment.strip()
    db.flush()
    _recalculate_course_rating(db, course)
    db.commit()
    db.refresh(course)

    return ReviewMutationResponse(
        id=review.id,
        average_rating=round(course.average_rating, 2),
        reviews_count=course.reviews_count,
    )


@router.delete("/me", response_model=ReviewMutationResponse)
def delete_my_course_review(
    course_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ReviewMutationResponse:
    course = _ensure_course_visible(db.get(Course, course_id), current_user)
    review = db.scalar(
        select(CourseReview).where(
            CourseReview.course_id == course.id,
            CourseReview.user_id == current_user.id,
        )
    )
    if review is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Ваш отзыв не найден.")

    deleted_id = review.id
    db.delete(review)
    db.flush()
    _recalculate_course_rating(db, course)
    db.commit()
    db.refresh(course)

    return ReviewMutationResponse(
        id=deleted_id,
        average_rating=round(course.average_rating, 2),
        reviews_count=course.reviews_count,
    )
