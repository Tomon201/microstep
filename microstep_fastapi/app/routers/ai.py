import json
from typing import Annotated, Literal
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.user import User
from app.routers.courses import create_course_with_lessons
from app.schemas.ai import AICourseGenerateRequest, AICourseGenerateResponse
from app.schemas.courses import CourseCreateRequest
from app.services.ai_generator import AICourseGenerationError, generate_ai_course_draft
from app.services.gamification import record_coin_transaction

router = APIRouter(prefix="/ai", tags=["AI Course Generation"])


@router.get("/config")
def get_ai_generation_config() -> dict:
    return {
        "cost_coins": settings.ai_course_generation_cost_coins,
        "default_lessons_count": 5,
        "supported_difficulties": ["beginner", "intermediate", "advanced"],
        "supported_languages": ["ru", "kk", "en"],
        "learning_goals": ["understand_topic", "practice", "exam_prep", "vocabulary"],
        "status_steps": [
            "Анализируем тему",
            "Подбираем структуру",
            "Создаём материалы и примеры",
            "Готовим мини-тест",
        ],
    }


async def _run_ai_generation_flow(
    db: Session,
    current_user: User,
    req: AICourseGenerateRequest,
) -> AICourseGenerateResponse:
    cost = settings.ai_course_generation_cost_coins
    if current_user.coins_balance < cost:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Недостаточно монет для ИИ-генерации курса (нужно {cost}, у вас {current_user.coins_balance}).",
        )

    try:
        draft, used_fallback = await generate_ai_course_draft(req)
    except AICourseGenerationError as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=exc.message,
        ) from exc

    record_coin_transaction(
        db,
        current_user,
        amount=-cost,
        tx_type="ai_generation",
        description=f"ИИ-генерация курса по теме «{req.topic.strip()[:80]}»",
    )

    saved_course_id: str | None = None
    if req.save_immediately:
        course = create_course_with_lessons(
            db,
            current_user,
            CourseCreateRequest(
                title=draft.title,
                description=draft.description,
                category=draft.category,
                tags=draft.tags,
                difficulty=draft.difficulty,
                is_public=req.is_public,
                price_coins=0,
                is_ai_generated=True,
                lessons=draft.lessons,
            ),
        )
        saved_course_id = course.id
    else:
        db.commit()

    db.refresh(current_user)
    return AICourseGenerateResponse(
        draft=draft,
        saved_course_id=saved_course_id,
        coins_charged=cost,
        remaining_coins_balance=current_user.coins_balance,
        generation_steps=[
            "Анализируем тему",
            "Подбираем структуру",
            f"Создаём материалы и примеры (1–{len(draft.lessons)})",
            "Готовим мини-тест",
        ],
        used_fallback=used_fallback,
    )


@router.post("/generate-course", response_model=AICourseGenerateResponse)
async def generate_course_json(
    payload: AICourseGenerateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> AICourseGenerateResponse:
    return await _run_ai_generation_flow(db, current_user, payload)


def _parse_learning_goals_form(raw: str) -> list[str]:
    cleaned = raw.strip()
    if not cleaned:
        return []
    if cleaned.startswith("["):
        try:
            parsed = json.loads(cleaned)
            if isinstance(parsed, list):
                return [str(x).strip() for x in parsed if str(x).strip()]
        except json.JSONDecodeError:
            pass
    return [part.strip() for part in cleaned.split(",") if part.strip()]


@router.post("/generate-course-from-file", response_model=AICourseGenerateResponse)
async def generate_course_from_file(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
    topic: Annotated[str, Form(min_length=2, max_length=300)],
    difficulty: Annotated[Literal["beginner", "intermediate", "advanced"], Form()] = "beginner",
    language: Annotated[Literal["ru", "kk", "en"], Form()] = "ru",
    lessons_count: Annotated[int, Form(ge=3, le=10)] = 5,
    learning_goals: Annotated[str, Form()] = "",
    extra_prompt: Annotated[str, Form()] = "",
    save_immediately: Annotated[bool, Form()] = False,
    is_public: Annotated[bool, Form()] = False,
    file: Annotated[UploadFile | None, File()] = None,
) -> AICourseGenerateResponse:
    source_notes = ""
    if file is not None:
        raw_bytes = await file.read()
        try:
            source_notes = raw_bytes.decode("utf-8-sig")[:15000]
        except UnicodeDecodeError as exc:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Загруженный конспект должен быть текстовым файлом в кодировке UTF-8 (.txt, .md, .csv).",
            ) from exc

    req = AICourseGenerateRequest(
        topic=topic,
        difficulty=difficulty,
        language=language,
        lessons_count=lessons_count,
        learning_goals=_parse_learning_goals_form(learning_goals),
        extra_prompt=extra_prompt,
        source_notes=source_notes,
        save_immediately=save_immediately,
        is_public=is_public,
    )
    return await _run_ai_generation_flow(db, current_user, req)
