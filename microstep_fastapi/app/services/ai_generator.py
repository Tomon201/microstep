import json
import httpx
from pydantic import ValidationError

from app.core.config import settings
from app.schemas.ai import AICourseGenerateRequest, AIGeneratedCourseDraft


class AICourseGenerationError(Exception):
    """Domain error with user-friendly message for UI Error states."""

    def __init__(self, message: str):
        super().__init__(message)
        self.message = message


def _strip_json_fences(raw: str) -> str:
    cleaned = raw.strip()
    if cleaned.startswith("```"):
        lines = cleaned.splitlines()
        if lines:
            lines = lines[1:]
        if lines and lines[-1].strip().startswith("```"):
            lines = lines[:-1]
        cleaned = "\n".join(lines).strip()
    return cleaned


def _build_local_fallback_draft(req: AICourseGenerateRequest) -> AIGeneratedCourseDraft:
    is_ru = req.language == "ru"
    topic = req.topic.strip()
    extra_hint = f" ({req.extra_prompt.strip()[:80]})" if req.extra_prompt.strip() else ""
    notes_excerpt = req.source_notes.strip()[:240]

    step_titles_ru = [
        f"Введение и ключевые идеи: {topic}",
        f"Базовые принципы и термины: {topic}",
        f"Практическое применение: {topic}",
        f"Частые ошибки и разбор кейсов: {topic}",
        f"Итоговое закрепление и чек-лист: {topic}",
        f"Продвинутые приёмы: {topic}",
        f"Инструменты и экосистема: {topic}",
        f"Мини-проект за 5 минут: {topic}",
        f"Оптимизация и лучшие практики: {topic}",
        f"Дорожная карта развития: {topic}",
    ]
    step_titles_en = [
        f"Introduction & Core Concepts: {topic}",
        f"Essential Terminology & Mental Models: {topic}",
        f"Hands-on Application: {topic}",
        f"Common Pitfalls & Case Studies: {topic}",
        f"Final Recap & Action Checklist: {topic}",
        f"Intermediate Patterns: {topic}",
        f"Tools & Ecosystem: {topic}",
        f"5-Minute Mini Challenge: {topic}",
        f"Best Practices & Optimization: {topic}",
        f"Next Steps Roadmap: {topic}",
    ]
    titles = step_titles_ru if is_ru else step_titles_en

    lessons = []
    for idx in range(req.lessons_count):
        step_num = idx + 1
        lesson_title = titles[idx % len(titles)]
        if is_ru:
            notes_block = f"\n\n### Конспект пользователя\n{notes_excerpt}" if notes_excerpt else ""
            theory = (
                f"## Шаг {step_num}. {lesson_title}\n\n"
                f"Это короткое **5-минутное микро-занятие** по теме «{topic}» "
                f"(уровень: `{req.difficulty}`){extra_hint}.\n\n"
                f"- Главный фокус урока: освоить 1 конкретный навык без перегрузки.\n"
                f"- Правило микрообучения: сразу применяйте идею на мини-примере.\n"
                f"- Ключевой вывод шага #{step_num}: регулярные 5 минут дают устойчивый навык.{notes_block}"
            )
            quizzes = [
                {
                    "question": f"Какой главный фокус занятия #{step_num} по теме «{topic}»?",
                    "question_type": "single_choice",
                    "options": [
                        "Освоить один конкретный микро-навык и закрепить на практике",
                        "Выучить всю энциклопедию за один вечер без практики",
                        "Пропустить базовые понятия",
                    ],
                    "correct_option_index": 0,
                    "explanation": "Микрообучение строится вокруг коротких сфокусированных шагов по 5 минут.",
                },
                {
                    "question": "Сколько минут занимает стандартный микро-урок в курсе?",
                    "question_type": "text_input",
                    "options": [],
                    "correct_text": "5",
                    "explanation": "Каждый урок рассчитан примерно на 5 минут концентрации.",
                },
            ]
            key_terms = [
                {
                    "term": f"{topic} — концепт #{step_num}.1",
                    "definition": f"Базовое понятие урока #{step_num} по теме «{topic}» для быстрого повторения в карточках.",
                },
                {
                    "term": f"{topic} — практика #{step_num}.2",
                    "definition": f"Ключевой приём применения знаний из шага #{step_num}.",
                },
                {
                    "term": "Микрошаг (Microstep)",
                    "definition": "Короткая 5-минутная учебная сессия с активным закреплением терминов.",
                },
            ]
        else:
            notes_block = f"\n\n### Source Notes\n{notes_excerpt}" if notes_excerpt else ""
            theory = (
                f"## Step {step_num}. {lesson_title}\n\n"
                f"This is a focused **5-minute micro-lesson** on **{topic}** "
                f"(level: `{req.difficulty}`){extra_hint}.\n\n"
                f"- Core goal: master one actionable concept at a time.\n"
                f"- Microlearning rule: test recall right after reading.{notes_block}"
            )
            quizzes = [
                {
                    "question": f"What is the primary goal of micro-lesson #{step_num} on {topic}?",
                    "question_type": "single_choice",
                    "options": [
                        "Master one focused concept and verify recall immediately",
                        "Memorize hundreds of pages at once",
                        "Skip active recall exercises",
                    ],
                    "correct_option_index": 0,
                    "explanation": "Short 5-minute lessons paired with active recall maximize retention.",
                },
                {
                    "question": "How many minutes does a standard Microstep lesson take?",
                    "question_type": "text_input",
                    "options": [],
                    "correct_text": "5",
                    "explanation": "Every Microstep lesson is designed for a 5-minute window.",
                },
            ]
            key_terms = [
                {
                    "term": f"{topic} — Concept #{step_num}.1",
                    "definition": f"Core concept from lesson #{step_num} on {topic} for Quizlet flashcards.",
                },
                {
                    "term": f"{topic} — Pattern #{step_num}.2",
                    "definition": f"Practical mental model introduced in step #{step_num}.",
                },
                {
                    "term": "Active Recall",
                    "definition": "Retrieving key definitions from memory right after a 5-minute lesson.",
                },
            ]

        lessons.append(
            {
                "title": lesson_title,
                "order_index": step_num,
                "estimated_minutes": 5,
                "theory_markdown": theory,
                "image_urls": [],
                "quizzes": quizzes,
                "key_terms": key_terms,
                "reward_coins": settings.lesson_completion_reward_coins,
            }
        )

    payload = {
        "title": f"{topic}: вводный микро-курс" if is_ru else f"{topic}: Micro-Course",
        "description": (
            f"Вводный курс из {req.lessons_count} занятий по 5 минут по теме «{topic}» с готовыми терминами для карточек."
            if is_ru
            else f"Introductory {req.lessons_count}-lesson 5-minute course on {topic} with ready-to-save flashcard terms."
        ),
        "category": "AI Generated",
        "tags": [topic.lower()[:32], req.difficulty, "microlearning"],
        "difficulty": req.difficulty,
        "lessons": lessons,
    }
    return AIGeneratedCourseDraft.model_validate(payload)


async def generate_ai_course_draft(req: AICourseGenerateRequest) -> tuple[AIGeneratedCourseDraft, bool]:
    """
    Generates and validates an AI course draft (including v9 key_terms for flashcards) via Pydantic v2.
    Returns (draft, used_fallback).
    """
    if not settings.ai_api_key:
        if settings.ai_local_fallback:
            return _build_local_fallback_draft(req), True
        raise AICourseGenerationError("Сервис ИИ-генерации временно не настроен на сервере.")

    system_prompt = (
        "You are an expert microlearning instructional designer. "
        "Return ONLY valid JSON matching this exact structure: "
        '{"title": str, "description": str, "category": str, "tags": [str], '
        '"difficulty": "beginner"|"intermediate"|"advanced", '
        '"lessons": [{"title": str, "order_index": int, "estimated_minutes": 5, '
        '"theory_markdown": str, "image_urls": [], '
        '"key_terms": [{"term": str, "definition": str}], '
        '"quizzes": [{"question": str, "question_type": "single_choice"|"text_input", '
        '"options": [str], "correct_option_index": int|null, "correct_text": str|null, "explanation": str}]}]}. '
        "Each lesson must be concise (5 minutes reading) with practical Markdown theory, "
        "3-5 key_terms for Quizlet flashcards, and 2 quiz questions."
    )
    user_prompt = (
        f"Topic: {req.topic}\n"
        f"Difficulty: {req.difficulty}\n"
        f"Language: {req.language}\n"
        f"Number of 5-minute lessons: {req.lessons_count}\n"
    )
    if req.extra_prompt.strip():
        user_prompt += f"Additional instructions: {req.extra_prompt.strip()}\n"
    if req.source_notes.strip():
        user_prompt += f"Source material / notes:\n{req.source_notes.strip()[:12000]}\n"

    endpoint = f"{settings.ai_base_url.rstrip('/')}/chat/completions"
    headers = {
        "Authorization": f"Bearer {settings.ai_api_key}",
        "Content-Type": "application/json",
    }
    body = {
        "model": settings.ai_model,
        "temperature": 0.4,
        "response_format": {"type": "json_object"},
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
    }

    try:
        async with httpx.AsyncClient(timeout=45.0) as client:
            resp = await client.post(endpoint, headers=headers, json=body)
            resp.raise_for_status()
            data = resp.json()
    except httpx.HTTPError as exc:
        raise AICourseGenerationError(
            "Не удалось получить ответ от ИИ. Проверьте подключение и попробуйте повторить."
        ) from exc

    try:
        raw_content = data["choices"][0]["message"]["content"]
        cleaned_json = _strip_json_fences(raw_content)
        parsed = json.loads(cleaned_json)
        draft = AIGeneratedCourseDraft.model_validate(parsed)
        return draft, False
    except (KeyError, IndexError, json.JSONDecodeError, ValidationError) as exc:
        raise AICourseGenerationError(
            "ИИ вернул некорректный формат курса. Монеты не списаны — нажмите «Повторить»."
        ) from exc
