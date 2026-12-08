from datetime import datetime
from pydantic import BaseModel, Field


class ReviewCreateRequest(BaseModel):
    rating: int = Field(ge=1, le=5)
    comment: str = Field(default="", max_length=2000)


class ReviewItemResponse(BaseModel):
    id: str
    user_id: str
    user_name: str
    avatar_url: str | None = None
    rating: int
    comment: str
    created_at: datetime


class CourseReviewsListResponse(BaseModel):
    average_rating: float
    reviews_count: int
    items: list[ReviewItemResponse]


class ReviewMutationResponse(BaseModel):
    id: str
    average_rating: float
    reviews_count: int
