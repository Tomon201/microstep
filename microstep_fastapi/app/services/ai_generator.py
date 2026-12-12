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


def _sanitize_llm_course_payload(parsed: dict, req: AICourseGenerateRequest) -> dict:
    """Normalizes common LLM JSON quirks (null arrays, missing defaults, quiz fields) before Pydantic validation."""
    if not isinstance(parsed, dict):
        return {}

    parsed["title"] = str(parsed.get("title") or f"{req.topic}").strip()[:200]
    parsed["description"] = str(parsed.get("description") or req.topic).strip()[:4000]
    parsed["category"] = str(parsed.get("category") or "AI Generated").strip()[:80]
    parsed["tags"] = [str(t) for t in (parsed.get("tags") or []) if t]
    if parsed.get("difficulty") not in {"beginner", "intermediate", "advanced"}:
        parsed["difficulty"] = req.difficulty

    raw_lessons = parsed.get("lessons") or []
    sanitized_lessons: list[dict] = []
    for idx, les in enumerate(raw_lessons, start=1):
        if not isinstance(les, dict):
            continue
        lesson_type = les.get("lesson_type")
        if lesson_type not in {"theory", "practice", "quiz"}:
            lesson_type = "theory"

        raw_examples = les.get("examples") or []
        clean_examples = []
        for ex in raw_examples:
            if isinstance(ex, dict):
                clean_examples.append(
                    {
                        "title": str(ex.get("title") or "Пример")[:200],
                        "code": str(ex.get("code") or ""),
                        "language": str(ex.get("language") or ""),
                        "explanation": str(ex.get("explanation") or ""),
                    }
                )

        raw_terms = les.get("key_terms") or []
        clean_terms = []
        for kt in raw_terms:
            if isinstance(kt, dict) and str(kt.get("term") or "").strip() and str(kt.get("definition") or "").strip():
                clean_terms.append(
                    {
                        "term": str(kt["term"]).strip()[:500],
                        "definition": str(kt["definition"]).strip()[:2000],
                    }
                )

        raw_quizzes = les.get("quizzes") or []
        clean_quizzes = []
        for q in raw_quizzes:
            if not isinstance(q, dict):
                continue
            q_type = q.get("question_type") or "single_choice"
            question = str(q.get("question") or "").strip()
            if len(question) < 2:
                continue

            options = [str(o) for o in (q.get("options") or []) if o is not None]
            pairs = [
                {"left": str(p["left"]).strip(), "right": str(p["right"]).strip()}
                for p in (q.get("pairs") or [])
                if isinstance(p, dict) and str(p.get("left") or "").strip() and str(p.get("right") or "").strip()
            ]
            ref_answer = (q.get("reference_answer") or q.get("correct_text") or "").strip() or None

            if q_type == "matching" and len(pairs) < 2:
                continue
            if q_type == "self_check" and not ref_answer:
                ref_answer = str(q.get("explanation") or "Сверьте свой ответ с теорией урока.").strip()
            if q_type == "single_choice":
                if len(options) < 2:
                    continue
                c_idx = q.get("correct_option_index")
                if not isinstance(c_idx, int) or not (0 <= c_idx < len(options)):
                    c_idx = 0
                q["correct_option_index"] = c_idx

            clean_quizzes.append(
                {
                    "question": question[:1000],
                    "question_type": q_type,
                    "code_snippet": q.get("code_snippet"),
                    "image_url": q.get("image_url"),
                    "options": options,
                    "correct_option_index": q.get("correct_option_index"),
                    "correct_option_indices": [int(i) for i in (q.get("correct_option_indices") or []) if isinstance(i, int)],
                    "correct_text": q.get("correct_text") or ref_answer,
                    "pairs": pairs,
                    "reference_answer": ref_answer,
                    "explanation": str(q.get("explanation") or ""),
                }
            )

        sanitized_lessons.append(
            {
                "title": str(les.get("title") or f"Урок {idx}").strip()[:200],
                "order_index": idx,
                "lesson_type": lesson_type,
                "estimated_minutes": max(1, min(30, int(les.get("estimated_minutes") or 5))),
                "theory_markdown": str(les.get("theory_markdown") or f"## {les.get('title') or req.topic}"),
                "image_urls": [str(u) for u in (les.get("image_urls") or []) if u],
                "examples": clean_examples,
                "key_terms": clean_terms,
                "quizzes": clean_quizzes,
                "reward_coins": settings.lesson_completion_reward_coins,
            }
        )

    parsed["lessons"] = sanitized_lessons
    return parsed


def _build_local_fallback_draft(req: AICourseGenerateRequest) -> AIGeneratedCourseDraft:
    lang = req.language
    topic = req.topic.strip()
    extra_hint = f" ({req.extra_prompt.strip()[:100]})" if req.extra_prompt.strip() else ""
    goals_hint = ", ".join(req.learning_goals[:4]) if req.learning_goals else ""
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
    step_titles_kk = [
        f"Кіріспе және негізгі идеялар: {topic}",
        f"Негізгі қағидалар мен терминдер: {topic}",
        f"Тәжірибелік қолдану: {topic}",
        f"Жиі кездесетін қателер мен талдау: {topic}",
        f"Қорытынды бекіту және чек-лист: {topic}",
        f"Кеңейтілген тәсілдер: {topic}",
        f"Құралдар мен экожүйе: {topic}",
        f"5 минуттық шағын жоба: {topic}",
        f"Оңтайландыру және үздік тәжірибелер: {topic}",
        f"Даму жол картасы: {topic}",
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
    if lang == "kk":
        titles = step_titles_kk
    elif lang == "en":
        titles = step_titles_en
    else:
        titles = step_titles_ru

    lessons = []
    for idx in range(req.lessons_count):
        step_num = idx + 1
        lesson_title = titles[idx % len(titles)]
        if lang == "kk":
            notes_block = f"\n\n### Қолданушы конспектісі\n{notes_excerpt}" if notes_excerpt else ""
            goals_line = f"- Оқу мақсаттары: {goals_hint}.\n" if goals_hint else ""
            theory = (
                f"## {step_num}-қадам. {lesson_title}\n\n"
                f"Бұл «{topic}» тақырыбы бойынша қысқа **5 минуттық микро-сабақ** "
                f"(деңгейі: `{req.difficulty}`){extra_hint}.\n\n"
                f"{goals_line}"
                f"- Сабақтың басты мақсаты: артық жүктемесіз 1 нақты дағдыны меңгеру.\n"
                f"- Микрооқыту ережесі: идеяны бірден шағын мысалда қолдану.{notes_block}"
            )
            examples = [
                {
                    "title": f"{step_num}-мысал: тәжірибелік үлгі",
                    "code": f"// {topic} — {step_num}-қадам\nconst step = {step_num};",
                    "language": "text",
                    "explanation": f"Осы мысал «{topic}» тақырыбының негізгі қағидасын көрсетеді.",
                }
            ]
            quiz_choice = {
                "question": f"«{topic}» тақырыбындағы #{step_num} сабақтың басты мақсаты қандай?",
                "question_type": "single_choice",
                "options": [
                    "Бір нақты микро-дағдыны меңгеріп, тәжірибеде бекіту",
                    "Бір кеште тәжірибесіз бәрін жаттап алу",
                    "Негізгі ұғымдарды өткізіп жіберу",
                ],
                "correct_option_index": 0,
                "explanation": "Микрооқыту 5 минуттық нақты қадамдарға негізделеді.",
            }
            quiz_matching = {
                "question": f"«{topic}» бойынша #{step_num} сабақ жұптарын сәйкестендіріңіз",
                "question_type": "matching",
                "pairs": [
                    {"left": f"{topic} #{step_num}.1", "right": "Негізгі ұғым"},
                    {"left": "5 минут", "right": "Сабақ ұзақтығы"},
                    {"left": "Өзін-өзі тексеру", "right": "Білімді бекіту"},
                ],
                "explanation": "Жұптарды сәйкестендіру терминдер мен анықтамаларды байланыстырады.",
            }
            quiz_self_check = {
                "question": f"«{topic}» тақырыбындағы #{step_num} сабақтың негізгі идеясын өз сөзіңізбен жазыңыз.",
                "question_type": "self_check",
                "reference_answer": f"Негізгі назар — «{topic}» бойынша бір практикалық тәсілді 5 минутта меңгеру.",
                "explanation": "Жауабыңызды эталонмен салыстырып, өзіңізді бағалаңыз.",
            }
            key_terms = [
                {
                    "term": f"{topic} — ұғым #{step_num}.1",
                    "definition": f"«{topic}» тақырыбындағы #{step_num} сабақтың негізгі термині.",
                },
                {
                    "term": f"{topic} — тәжірибе #{step_num}.2",
                    "definition": f"#{step_num} қадамдағы білімді қолдану тәсілі.",
                },
                {
                    "term": "MicroStep",
                    "definition": "Терминдерді белсенді қайталауы бар 5 минуттық оқу сессиясы.",
                },
            ]
        elif lang == "ru":
            notes_block = f"\n\n### Конспект пользователя\n{notes_excerpt}" if notes_excerpt else ""
            goals_line = f"- Цели урока: {goals_hint}.\n" if goals_hint else ""
            theory = (
                f"## Шаг {step_num}. {lesson_title}\n\n"
                f"Это короткое **5-минутное микро-занятие** по теме «{topic}» "
                f"(уровень: `{req.difficulty}`){extra_hint}.\n\n"
                f"{goals_line}"
                f"- Главный фокус урока: освоить 1 конкретный навык без перегрузки.\n"
                f"- Правило микрообучения: сразу применяйте идею на мини-примере.\n"
                f"- Ключевой вывод шага #{step_num}: регулярные 5 минут дают устойчивый навык.{notes_block}"
            )
            examples = [
                {
                    "title": f"Пример к шагу {step_num}",
                    "code": f"# {topic} — Шаг {step_num}\nresult = apply_microstep(step={step_num})\nprint(result)",
                    "language": "python",
                    "explanation": f"Короткий практический разбор по теме «{topic}» на 1–2 минуты.",
                }
            ]
            quiz_choice = {
                "question": f"Какой главный фокус занятия #{step_num} по теме «{topic}»?",
                "question_type": "single_choice",
                "options": [
                    "Освоить один конкретный микро-навык и закрепить на практике",
                    "Выучить всю энциклопедию за один вечер без практики",
                    "Пропустить базовые понятия",
                ],
                "correct_option_index": 0,
                "explanation": "Микрообучение строится вокруг коротких сфокусированных шагов по 5 минут.",
            }
            quiz_matching = {
                "question": f"Сопоставьте ключевые элементы урока #{step_num} по теме «{topic}»",
                "question_type": "matching",
                "pairs": [
                    {"left": f"Концепт #{step_num}", "right": f"Основа темы «{topic}»"},
                    {"left": "5 минут", "right": "Длительность микро-урока"},
                    {"left": "Карточки", "right": "Закрепление терминов"},
                ],
                "explanation": "Сопоставление пар помогает быстрее связать теорию с практикой.",
            }
            quiz_self_check = {
                "question": f"Сформулируйте своими словами главный вывод шага #{step_num} по теме «{topic}».",
                "question_type": "self_check",
                "reference_answer": f"Изучить один конкретный аспект темы «{topic}» и сразу закрепить его на примере.",
                "explanation": "Сравните свой ответ с эталоном и отметьте результат самопроверки.",
            }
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
                    "term": "Микрошаг (MicroStep)",
                    "definition": "Короткая 5-минутная учебная сессия с активным закреплением терминов.",
                },
            ]
        else:
            notes_block = f"\n\n### Source Notes\n{notes_excerpt}" if notes_excerpt else ""
            goals_line = f"- Learning goals: {goals_hint}.\n" if goals_hint else ""
            theory = (
                f"## Step {step_num}. {lesson_title}\n\n"
                f"This is a focused **5-minute micro-lesson** on **{topic}** "
                f"(level: `{req.difficulty}`){extra_hint}.\n\n"
                f"{goals_line}"
                f"- Core goal: master one actionable concept at a time.\n"
                f"- Microlearning rule: test recall right after reading.{notes_block}"
            )
            examples = [
                {
                    "title": f"Step {step_num} Example",
                    "code": f"# {topic} — Step {step_num}\nprint('MicroStep #{step_num}')",
                    "language": "python",
                    "explanation": f"Hands-on snippet illustrating step #{step_num} of {topic}.",
                }
            ]
            quiz_choice = {
                "question": f"What is the primary goal of micro-lesson #{step_num} on {topic}?",
                "question_type": "single_choice",
                "options": [
                    "Master one focused concept and verify recall immediately",
                    "Memorize hundreds of pages at once",
                    "Skip active recall exercises",
                ],
                "correct_option_index": 0,
                "explanation": "Short 5-minute lessons paired with active recall maximize retention.",
            }
            quiz_matching = {
                "question": f"Match the pairs for {topic} (Lesson #{step_num})",
                "question_type": "matching",
                "pairs": [
                    {"left": f"Concept #{step_num}", "right": f"Core idea of {topic}"},
                    {"left": "5 minutes", "right": "Micro-lesson duration"},
                    {"left": "Flashcards", "right": "Spaced term recall"},
                ],
                "explanation": "Matching reinforces relationships between terms and meanings.",
            }
            quiz_self_check = {
                "question": f"Explain the key takeaway from step #{step_num} on {topic} in your own words.",
                "question_type": "self_check",
                "reference_answer": f"Focus on one practical concept in {topic} and reinforce it with a quick exercise.",
                "explanation": "Compare your response with the reference answer to self-grade.",
            }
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

        if idx == 0:
            quizzes = [quiz_choice, quiz_matching]
        elif idx == 1:
            quizzes = [quiz_matching, quiz_self_check]
        elif idx % 3 == 0:
            quizzes = [quiz_choice, quiz_self_check]
        elif idx % 3 == 1:
            quizzes = [quiz_matching, quiz_choice]
        else:
            quizzes = [quiz_self_check, quiz_matching]

        lessons.append(
            {
                "title": lesson_title,
                "order_index": step_num,
                "lesson_type": "practice" if idx % 2 == 1 else "theory",
                "estimated_minutes": 5,
                "theory_markdown": theory,
                "image_urls": [],
                "examples": examples,
                "quizzes": quizzes,
                "key_terms": key_terms,
                "reward_coins": settings.lesson_completion_reward_coins,
            }
        )

    if lang == "kk":
        course_title = f"{topic}: кіріспе микро-курс"
        course_desc = f"«{topic}» тақырыбы бойынша {req.lessons_count} қысқа 5 минуттық сабақтан тұратын кіріспе курс."
    elif lang == "ru":
        course_title = f"{topic}: вводный микро-курс"
        course_desc = (
            f"Вводный курс из {req.lessons_count} занятий по 5 минут по теме «{topic}» "
            "с готовыми терминами для карточек."
        )
    else:
        course_title = f"{topic}: Micro-Course"
        course_desc = (
            f"Introductory {req.lessons_count}-lesson 5-minute course on {topic} "
            "with ready-to-save flashcard terms."
        )

    payload = {
        "title": course_title,
        "description": course_desc,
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
        '"lessons": [{"title": str, "order_index": int, "lesson_type": "theory"|"practice"|"quiz", "estimated_minutes": 5, '
        '"theory_markdown": str, "image_urls": [], '
        '"examples": [{"title": str, "code": str, "language": str, "explanation": str}], '
        '"key_terms": [{"term": str, "definition": str}], '
        '"quizzes": [{"question": str, "question_type": "single_choice"|"matching"|"self_check", '
        '"options": [str], "correct_option_index": int|null, '
        '"pairs": [{"left": str, "right": str}], "reference_answer": str|null, "explanation": str}]}]}. '
        "Each lesson must be concise (5 minutes reading) with practical Markdown theory, "
        "1 practical example in examples, 3-5 key_terms for Quizlet flashcards, and 2 quiz tasks "
        "mixing single_choice, matching (3 pairs), and self_check across the course. "
        f"You MUST output EXACTLY {req.lessons_count} lessons in the lessons array. "
        "Never use null for arrays — always use []."
    )
    user_prompt = (
        f"Topic: {req.topic}\n"
        f"Difficulty: {req.difficulty}\n"
        f"Language: {req.language}\n"
        f"EXACT number of 5-minute lessons required: {req.lessons_count}\n"
    )
    if req.learning_goals:
        user_prompt += f"Learning goals: {', '.join(req.learning_goals)}\n"
    if req.extra_prompt.strip():
        user_prompt += f"User wishes (what exactly they want in the course): {req.extra_prompt.strip()}\n"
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
        parsed = _sanitize_llm_course_payload(json.loads(cleaned_json), req)
        draft = AIGeneratedCourseDraft.model_validate(parsed)
        return draft, False
    except (KeyError, IndexError, json.JSONDecodeError, ValidationError) as exc:
        raise AICourseGenerationError(
            "ИИ вернул некорректный формат курса. Монеты не списаны — нажмите «Повторить»."
        ) from exc
