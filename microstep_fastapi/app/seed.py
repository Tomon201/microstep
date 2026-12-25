"""Safe, strictly idempotent demo database seeder for local verification.

Usage:
    python -m app.seed             # Insert demo records if missing (idempotent)
    python -m app.seed --cleanup   # Delete ONLY demo records owned by demo1/demo2

Automatic startup hook in ``main.py`` runs only when ``SEED_DEMO_DATA=true``.
Keep ``SEED_DEMO_DATA=false`` in production / Neon Postgres.
"""

from __future__ import annotations

import argparse
from datetime import datetime, timedelta, timezone
from typing import Any

from sqlalchemy import delete, func, or_, select
from sqlalchemy.orm import Session

from app.core.database import Base, SessionLocal, engine
from app.core.migrations import run_safe_schema_migrations
from app.core.security import hash_password
import app.models  # noqa: F401 - register all SQLAlchemy models in Base.metadata
from app.models.battle import (
    Battlefield,
    BattlefieldQuestion,
    BattleRoom,
    BattleRoomParticipant,
)
from app.models.course import (
    Course,
    CourseBookmark,
    CourseEnrollment,
    CourseModule,
    CourseReview,
    Lesson,
    LessonCompletion,
)
from app.models.quizlet import (
    FavoriteTerm,
    FlashcardTerm,
    Folder,
    QuizletSessionResult,
    StudyModule,
    UserSavedFolder,
    UserTermProgress,
)
from app.models.user import (
    CoinTransaction,
    StudyActivityDay,
    User,
    UserAchievement,
    UserMistakeItem,
)
from app.schemas.battles import BattlefieldCreateRequest
from app.schemas.courses import CourseCreateRequest
from app.schemas.quizlet import FolderCreateRequest, ModuleCreateRequest
from app.services.gamification import sync_user_achievements

DEMO_PASSWORD = "DemoPass123!"
DEMO1_EMAIL = "demo1@example.com"
DEMO2_EMAIL = "demo2@example.com"
DEMO_EMAILS = (DEMO1_EMAIL, DEMO2_EMAIL)


def _resolve_unique_username(db: Session, base_username: str) -> str:
    candidate = base_username
    suffix = 1
    while db.scalar(select(User.id).where(User.username == candidate)) is not None:
        candidate = f"{base_username}_seed" if suffix == 1 else f"{base_username}_seed_{suffix}"
        suffix += 1
    return candidate


def _get_or_create_demo_user(
    db: Session,
    *,
    email: str,
    username: str,
    display_name: str,
    bio: str,
    coins_balance: int,
    xp_total: int,
    current_streak: int,
    longest_streak: int,
    last_study_date: Any,
    transactions: list[tuple[int, str, str]],
) -> tuple[User, bool]:
    existing = db.scalar(select(User).where(User.email == email))
    if existing is not None:
        return existing, False

    unique_username = _resolve_unique_username(db, username)
    user = User(
        username=unique_username,
        password_hash=hash_password(DEMO_PASSWORD),
        display_name=display_name,
        email=email,
        bio=bio,
        is_guest=False,
        xp_total=xp_total,
        coins_balance=coins_balance,
        current_streak=current_streak,
        longest_streak=longest_streak,
        last_study_date=last_study_date,
        preferred_lang="ru",
        reminder_enabled=True,
        reminder_time="20:00",
    )
    db.add(user)
    db.flush()

    for amount, tx_type, description in transactions:
        db.add(
            CoinTransaction(
                user_id=user.id,
                amount=amount,
                tx_type=tx_type,
                description=description,
            )
        )
    db.flush()
    return user, True


def _build_course_specs() -> list[CourseCreateRequest]:
    python_course = CourseCreateRequest.model_validate(
        {
            "title": "Python: быстрый старт",
            "description": (
                "Практический микрокурс по базовому синтаксису Python: "
                "типы данных, коллекции и функции за 15 минут."
            ),
            "category": "Программирование",
            "tags": ["python", "основы", "практика"],
            "difficulty": "beginner",
            "is_public": True,
            "is_draft": False,
            "price_coins": 0,
            "is_ai_generated": False,
            "modules": [
                {
                    "title": "Основы синтаксиса",
                    "order_index": 1,
                    "lessons": [
                        {
                            "title": "Переменные, типы данных и f-строки",
                            "order_index": 1,
                            "lesson_type": "theory",
                            "estimated_minutes": 5,
                            "reward_coins": 10,
                            "theory_markdown": (
                                "### Переменные и базовые типы\n"
                                "В Python переменные не требуют явного объявления типа — тип "
                                "определяется значением во время выполнения (`int`, `float`, `str`, `bool`).\n\n"
                                "### f-строки\n"
                                "Префикс `f` перед строкой позволяет подставлять значения и выражения "
                                "прямо внутри фигурных скобок `{}`."
                            ),
                            "examples": [
                                {
                                    "title": "Форматирование строки с переменными",
                                    "language": "python",
                                    "code": 'name = "Алиса"\nlessons = 3\nprint(f"{name} прошла {lessons} урока")',
                                    "explanation": "f-строка автоматически преобразует число в текст при подстановке.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Динамическая типизация",
                                    "definition": "Тип данных связан со значением объекта и проверяется во время выполнения программы.",
                                },
                                {
                                    "term": "f-строка",
                                    "definition": "Форматированный строковый литерал в Python с подстановкой выражений внутри {}.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "Какой тип данных вернёт выражение type(3.14)?",
                                    "question_type": "single_choice",
                                    "options": ["int", "float", "str", "bool"],
                                    "correct_option_index": 1,
                                    "explanation": "Числа с дробной частью относятся к типу float.",
                                },
                                {
                                    "question": "В f-строке можно вычислять простые выражения прямо внутри {}.",
                                    "question_type": "true_false",
                                    "options": ["Верно", "Неверно"],
                                    "correct_option_index": 0,
                                    "explanation": 'Например, f"{2 + 2}" вернёт строку "4".',
                                },
                            ],
                        },
                        {
                            "title": "Списки, словари и циклы",
                            "order_index": 2,
                            "lesson_type": "practice",
                            "estimated_minutes": 5,
                            "reward_coins": 10,
                            "theory_markdown": (
                                "### Основные коллекции\n"
                                "- `list` — упорядоченная изменяемая последовательность элементов.\n"
                                "- `dict` — пары «ключ: значение» с быстрым поиском по ключу.\n"
                                "- `set` — изменяемое множество уникальных элементов.\n"
                                "- `tuple` — неизменяемый кортеж.\n\n"
                                "### Цикл for\n"
                                "Используется для перебора элементов коллекции или диапазона `range()`."
                            ),
                            "examples": [
                                {
                                    "title": "Генератор списка квадратов",
                                    "language": "python",
                                    "code": "nums = [1, 2, 3, 4]\nsquares = [n * n for n in nums]\nprint(squares)  # [1, 4, 9, 16]",
                                    "explanation": "List comprehension компактно создаёт новый список на основе итерируемого объекта.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Список (list)",
                                    "definition": "Упорядоченная изменяемая коллекция Python, допускающая дубликаты.",
                                },
                                {
                                    "term": "Словарь (dict)",
                                    "definition": "Хранилище пар «ключ: значение» со средним временем доступа O(1).",
                                },
                                {
                                    "term": "Генератор списка",
                                    "definition": "Компактный синтаксис [expr for x in iterable] для построения нового списка.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "Какая коллекция гарантирует уникальность всех элементов?",
                                    "question_type": "single_choice",
                                    "options": ["list", "tuple", "set", "str"],
                                    "correct_option_index": 2,
                                    "explanation": "Множество set автоматически исключает повторяющиеся значения.",
                                },
                                {
                                    "question": "Какие коллекции в Python являются изменяемыми (mutable)?",
                                    "question_type": "multiple_choice",
                                    "options": ["list", "tuple", "dict", "set"],
                                    "correct_option_indices": [0, 2, 3],
                                    "explanation": "list, dict и set можно изменять на месте, а tuple неизменяем.",
                                },
                                {
                                    "question": "Сопоставьте тип коллекции с его свойством.",
                                    "question_type": "matching",
                                    "pairs": [
                                        {"left": "tuple", "right": "Неизменяемая последовательность"},
                                        {"left": "dict", "right": "Пары ключ: значение"},
                                        {"left": "set", "right": "Только уникальные элементы"},
                                    ],
                                    "explanation": "Каждая структура данных в Python решает свой класс задач.",
                                },
                            ],
                        },
                    ],
                },
                {
                    "title": "Функции и практика",
                    "order_index": 2,
                    "lessons": [
                        {
                            "title": "Функции, аргументы и самопроверка",
                            "order_index": 3,
                            "lesson_type": "quiz",
                            "estimated_minutes": 5,
                            "reward_coins": 15,
                            "theory_markdown": (
                                "### Объявление функций\n"
                                "Функции объявляются ключевым словом `def`, могут принимать аргументы со "
                                "значениями по умолчанию и возвращать результат оператором `return`.\n\n"
                                "Небольшие функции с понятным именем упрощают чтение и повторное использование кода."
                            ),
                            "examples": [
                                {
                                    "title": "Функция с аргументом по умолчанию",
                                    "language": "python",
                                    "code": 'def greet(name: str = "мир") -> str:\n    return f"Привет, {name}!"',
                                    "explanation": "Если аргумент не передан, используется значение по умолчанию.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Сигнатура функции",
                                    "definition": "Имя функции, список её параметров, типы и возвращаемое значение.",
                                },
                                {
                                    "term": "Значение по умолчанию",
                                    "definition": "Значение параметра, которое подставляется, если аргумент не передан при вызове.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "Что вернёт функция, в которой нет оператора return?",
                                    "question_type": "single_choice",
                                    "options": ["0", "False", "None", "Пустую строку"],
                                    "correct_option_index": 2,
                                    "explanation": "По умолчанию любая функция в Python возвращает None.",
                                },
                                {
                                    "question": "Какое ключевое слово используется для объявления функции в Python?",
                                    "question_type": "text_input",
                                    "correct_text": "def",
                                    "explanation": "Объявление всегда начинается с def имя_функции(...):",
                                },
                                {
                                    "question": "Объясните, зачем указывать значения параметров по умолчанию в функциях.",
                                    "question_type": "self_check",
                                    "reference_answer": (
                                        "Значения по умолчанию делают параметры необязательными, "
                                        "упрощают вызов функции для частых сценариев и снижают число дублирующихся обёрток."
                                    ),
                                    "explanation": "Не забудьте: изменяемые значения вроде [] лучше заменять на None.",
                                },
                            ],
                        }
                    ],
                },
            ],
        }
    )

    algebra_course = CourseCreateRequest.model_validate(
        {
            "title": "Алгебра и логика",
            "description": (
                "Краткий вводный курс по булевой логике, операциям над множествами "
                "и решению базовых уравнений."
            ),
            "category": "Математика",
            "tags": ["алгебра", "логика", "множества"],
            "difficulty": "intermediate",
            "is_public": True,
            "is_draft": False,
            "price_coins": 0,
            "is_ai_generated": False,
            "modules": [
                {
                    "title": "Логика и множества",
                    "order_index": 1,
                    "lessons": [
                        {
                            "title": "Высказывания и таблицы истинности",
                            "order_index": 1,
                            "lesson_type": "theory",
                            "estimated_minutes": 5,
                            "reward_coins": 10,
                            "theory_markdown": (
                                "### Логические связки\n"
                                "- **Конъюнкция** (`A AND B`) истинна только когда истинны оба высказывания.\n"
                                "- **Дизъюнкция** (`A OR B`) ложна только когда ложны оба высказывания.\n"
                                "- **Отрицание** (`NOT A`) меняет значение на противоположное.\n\n"
                                "Законы де Моргана позволяют раскрывать отрицание над скобками."
                            ),
                            "examples": [
                                {
                                    "title": "Законы де Моргана",
                                    "language": "text",
                                    "code": "NOT (A AND B) = (NOT A) OR (NOT B)\nNOT (A OR B)  = (NOT A) AND (NOT B)",
                                    "explanation": "При внесении отрицания внутрь скобок связка AND меняется на OR и наоборот.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Конъюнкция",
                                    "definition": "Логическое И (AND): истинно лишь при истинности всех операндов.",
                                },
                                {
                                    "term": "Дизъюнкция",
                                    "definition": "Логическое ИЛИ (OR): истинно, если истинен хотя бы один операнд.",
                                },
                                {
                                    "term": "Законы де Моргана",
                                    "definition": "Правила преобразования отрицания конъюнкции и дизъюнкции.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "При каких значениях A и B выражение (A AND B) истинно?",
                                    "question_type": "single_choice",
                                    "options": [
                                        "Когда истинны оба высказывания",
                                        "Когда истинно хотя бы одно",
                                        "Когда оба ложны",
                                    ],
                                    "correct_option_index": 0,
                                    "explanation": "Конъюнкция возвращает истину только для пары (True, True).",
                                },
                                {
                                    "question": "Выражение NOT (A OR B) эквивалентно (NOT A) AND (NOT B).",
                                    "question_type": "true_false",
                                    "options": ["Верно", "Неверно"],
                                    "correct_option_index": 0,
                                    "explanation": "Это второй закон де Моргана.",
                                },
                            ],
                        },
                        {
                            "title": "Операции над множествами",
                            "order_index": 2,
                            "lesson_type": "practice",
                            "estimated_minutes": 5,
                            "reward_coins": 10,
                            "theory_markdown": (
                                "### Базовые операции\n"
                                "- **Объединение** (`A ∪ B`): элементы, входящие хотя бы в одно множество.\n"
                                "- **Пересечение** (`A ∩ B`): элементы, общие для обоих множеств.\n"
                                "- **Разность** (`A \\ B`): элементы из `A`, которых нет в `B`."
                            ),
                            "examples": [
                                {
                                    "title": "Пример с двумя множествами",
                                    "language": "text",
                                    "code": "A = {1, 2, 3}, B = {3, 4, 5}\nA ∪ B = {1, 2, 3, 4, 5}\nA ∩ B = {3}",
                                    "explanation": "Число 3 входит в оба множества, поэтому образует пересечение.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Объединение множеств",
                                    "definition": "Множество всех элементов, принадлежащих хотя бы одному из исходных множеств.",
                                },
                                {
                                    "term": "Пересечение множеств",
                                    "definition": "Множество элементов, которые одновременно входят в оба множества.",
                                },
                                {
                                    "term": "Мощность множества",
                                    "definition": "Количество уникальных элементов, содержащихся в конечном множестве.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "Сопоставьте обозначение операции с её смыслом.",
                                    "question_type": "matching",
                                    "pairs": [
                                        {"left": "A ∪ B", "right": "Объединение"},
                                        {"left": "A ∩ B", "right": "Пересечение"},
                                        {"left": "A \\ B", "right": "Разность"},
                                    ],
                                    "explanation": "Стандартные обозначения теории множеств.",
                                },
                                {
                                    "question": "Какие элементы входят в пересечение {2, 4, 6} ∩ {4, 6, 8}?",
                                    "question_type": "multiple_choice",
                                    "options": ["2", "4", "6", "8"],
                                    "correct_option_indices": [1, 2],
                                    "explanation": "Только 4 и 6 присутствуют одновременно в обоих множествах.",
                                },
                            ],
                        },
                    ],
                },
                {
                    "title": "Уравнения на практике",
                    "order_index": 2,
                    "lessons": [
                        {
                            "title": "Линейные и квадратные уравнения",
                            "order_index": 3,
                            "lesson_type": "quiz",
                            "estimated_minutes": 5,
                            "reward_coins": 15,
                            "theory_markdown": (
                                "### Дискриминант квадратного уравнения\n"
                                "Для уравнения `ax² + bx + c = 0` дискриминант равен `D = b² - 4ac`.\n"
                                "- Если `D > 0` — два различных действительных корня.\n"
                                "- Если `D = 0` — один корень кратности 2.\n"
                                "- Если `D < 0` — действительных корней нет."
                            ),
                            "examples": [
                                {
                                    "title": "Разбор уравнения x² - 5x + 6 = 0",
                                    "language": "text",
                                    "code": "D = (-5)² - 4 * 1 * 6 = 25 - 24 = 1\nx1 = (5 - 1) / 2 = 2, x2 = (5 + 1) / 2 = 3",
                                    "explanation": "По теореме Виета: x1 + x2 = 5 и x1 * x2 = 6.",
                                }
                            ],
                            "key_terms": [
                                {
                                    "term": "Дискриминант",
                                    "definition": "Выражение D = b² - 4ac, определяющее число действительных корней квадратного уравнения.",
                                },
                                {
                                    "term": "Теорема Виета",
                                    "definition": "Связывает сумму (-b/a) и произведение (c/a) корней квадратного уравнения с коэффициентами.",
                                },
                            ],
                            "quizzes": [
                                {
                                    "question": "Сколько действительных корней имеет уравнение x² - 5x + 6 = 0?",
                                    "question_type": "text_input",
                                    "correct_text": "2",
                                    "explanation": "Дискриминант D = 1 > 0, поэтому уравнение имеет 2 корня (2 и 3).",
                                },
                                {
                                    "question": "Сформулируйте правило определения числа корней по знаку дискриминанта.",
                                    "question_type": "self_check",
                                    "reference_answer": (
                                        "При D > 0 два различных действительных корня, при D = 0 один корень "
                                        "кратности 2, при D < 0 действительных корней нет."
                                    ),
                                    "explanation": "Это базовый критерий для любого квадратного уравнения с действительными коэффициентами.",
                                },
                            ],
                        }
                    ],
                },
            ],
        }
    )

    return [python_course, algebra_course]


def _get_or_create_course(
    db: Session,
    author: User,
    spec: CourseCreateRequest,
) -> tuple[Course, bool, dict[int, Lesson]]:
    existing = db.scalar(
        select(Course).where(Course.author_id == author.id, Course.title == spec.title)
    )
    if existing is not None:
        lessons = list(
            db.scalars(
                select(Lesson)
                .where(Lesson.course_id == existing.id)
                .order_by(Lesson.order_index)
            )
        )
        return existing, False, {les.order_index: les for les in lessons}

    course = Course(
        author_id=author.id,
        title=spec.title.strip(),
        description=spec.description.strip(),
        cover_url=spec.cover_url,
        category=spec.category.strip() or "General",
        tags=list(spec.tags),
        difficulty=spec.difficulty,
        is_public=spec.is_public,
        is_draft=spec.is_draft,
        price_coins=spec.price_coins,
        is_ai_generated=spec.is_ai_generated,
        lessons_count=0,
        enrolled_count=0,
    )
    db.add(course)
    db.flush()

    total_lessons = 0
    lessons_by_order: dict[int, Lesson] = {}
    for mod_idx, mod_in in enumerate(spec.modules, start=1):
        mod_row = CourseModule(
            course_id=course.id,
            title=mod_in.title.strip(),
            order_index=mod_in.order_index or mod_idx,
        )
        db.add(mod_row)
        db.flush()

        for lesson_in in mod_in.lessons:
            total_lessons += 1
            order_idx = lesson_in.order_index or total_lessons
            lesson_row = Lesson(
                course_id=course.id,
                module_id=mod_row.id,
                order_index=order_idx,
                title=lesson_in.title.strip(),
                lesson_type=lesson_in.lesson_type,
                estimated_minutes=lesson_in.estimated_minutes,
                theory_markdown=lesson_in.theory_markdown,
                video_url=lesson_in.video_url,
                image_urls=list(lesson_in.image_urls),
                examples=[ex.model_dump() for ex in lesson_in.examples],
                quizzes=[q.model_dump() for q in lesson_in.quizzes],
                key_terms=[kt.model_dump() for kt in lesson_in.key_terms],
                reward_coins=lesson_in.reward_coins,
            )
            db.add(lesson_row)
            db.flush()
            lessons_by_order[order_idx] = lesson_row

    for lesson_in in spec.lessons:
        total_lessons += 1
        order_idx = lesson_in.order_index or total_lessons
        lesson_row = Lesson(
            course_id=course.id,
            module_id=lesson_in.module_id,
            order_index=order_idx,
            title=lesson_in.title.strip(),
            lesson_type=lesson_in.lesson_type,
            estimated_minutes=lesson_in.estimated_minutes,
            theory_markdown=lesson_in.theory_markdown,
            video_url=lesson_in.video_url,
            image_urls=list(lesson_in.image_urls),
            examples=[ex.model_dump() for ex in lesson_in.examples],
            quizzes=[q.model_dump() for q in lesson_in.quizzes],
            key_terms=[kt.model_dump() for kt in lesson_in.key_terms],
            reward_coins=lesson_in.reward_coins,
        )
        db.add(lesson_row)
        db.flush()
        lessons_by_order[order_idx] = lesson_row

    course.lessons_count = total_lessons
    db.flush()
    return course, True, lessons_by_order


def _ensure_enrollment_and_progress(
    db: Session,
    *,
    user: User,
    course: Course,
    completed_lessons: list[tuple[Lesson, int, int, int]],
    seed_completions: bool,
) -> int:
    created_completions = 0
    enrollment = db.scalar(
        select(CourseEnrollment).where(
            CourseEnrollment.user_id == user.id,
            CourseEnrollment.course_id == course.id,
        )
    )
    enrollment_created = False
    if enrollment is None:
        enrollment = CourseEnrollment(
            user_id=user.id,
            course_id=course.id,
            purchased_price=0,
            completed_lessons_count=0,
            progress_percent=0.0,
            is_completed=False,
        )
        db.add(enrollment)
        db.flush()
        enrollment_created = True

    if seed_completions:
        for lesson, score, max_score, seconds in completed_lessons:
            existing_comp = db.scalar(
                select(LessonCompletion.id).where(
                    LessonCompletion.user_id == user.id,
                    LessonCompletion.lesson_id == lesson.id,
                )
            )
            if existing_comp is None:
                db.add(
                    LessonCompletion(
                        user_id=user.id,
                        course_id=course.id,
                        lesson_id=lesson.id,
                        score=score,
                        max_score=max_score,
                        time_spent_seconds=seconds,
                    )
                )
                created_completions += 1
        db.flush()

    if enrollment_created or created_completions > 0:
        completed_count = int(
            db.scalar(
                select(func.count(LessonCompletion.id)).where(
                    LessonCompletion.user_id == user.id,
                    LessonCompletion.course_id == course.id,
                )
            )
            or 0
        )
        enrollment.completed_lessons_count = completed_count
        if course.lessons_count > 0:
            enrollment.progress_percent = round(
                min(100.0, (completed_count / course.lessons_count) * 100.0), 1
            )
            enrollment.is_completed = completed_count >= course.lessons_count
        else:
            enrollment.progress_percent = 0.0
            enrollment.is_completed = False

        course.enrolled_count = int(
            db.scalar(
                select(func.count(CourseEnrollment.id)).where(
                    CourseEnrollment.course_id == course.id
                )
            )
            or 0
        )

    return created_completions


def _get_or_create_folder(
    db: Session,
    owner: User,
    spec: FolderCreateRequest,
) -> tuple[Folder, bool]:
    existing = db.scalar(
        select(Folder).where(Folder.owner_id == owner.id, Folder.title == spec.title)
    )
    if existing is not None:
        return existing, False

    folder = Folder(
        owner_id=owner.id,
        title=spec.title.strip(),
        description=spec.description.strip(),
        color_hex=spec.color_hex.strip() or "#0D9488",
        icon_name=spec.icon_name.strip() or "folder",
        is_public=spec.is_public,
    )
    db.add(folder)
    db.flush()
    return folder, True


def _get_or_create_module(
    db: Session,
    owner: User,
    spec: ModuleCreateRequest,
) -> tuple[StudyModule, bool, list[FlashcardTerm]]:
    existing = db.scalar(
        select(StudyModule).where(StudyModule.owner_id == owner.id, StudyModule.title == spec.title)
    )
    if existing is not None:
        terms = list(
            db.scalars(
                select(FlashcardTerm)
                .where(FlashcardTerm.module_id == existing.id)
                .order_by(FlashcardTerm.order_index)
            )
        )
        return existing, False, terms

    module = StudyModule(
        owner_id=owner.id,
        folder_id=spec.folder_id,
        title=spec.title.strip(),
        description=spec.description.strip(),
        is_public=spec.is_public,
        terms_count=len(spec.terms),
    )
    db.add(module)
    db.flush()

    created_terms: list[FlashcardTerm] = []
    for idx, t in enumerate(spec.terms, start=1):
        term_row = FlashcardTerm(
            module_id=module.id,
            term=t.term.strip(),
            definition=t.definition.strip(),
            image_url=t.image_url,
            order_index=idx,
        )
        db.add(term_row)
        created_terms.append(term_row)
    db.flush()
    return module, True, created_terms


def _build_battlefield_specs() -> list[tuple[str, BattlefieldCreateRequest]]:
    bf_python = BattlefieldCreateRequest.model_validate(
        {
            "title": "Python и алгоритмы",
            "description": (
                "Публичный шаблон со смешанной сложностью, метками тем и разным числом "
                "вариантов ответа (2, 3 и 4)."
            ),
            "visibility": "public",
            "answer_time_sec": 15,
            "pick_time_sec": 7,
            "scoring_mode": "speed_bonus",
            "max_questions": None,
            "questions": [
                {
                    "text": "Можно ли изменить элемент кортежа (tuple) в Python напрямую по индексу?",
                    "options": ["Да, как в обычном списке", "Нет, кортеж неизменяем"],
                    "correct_index": 1,
                    "picker_label": "Типы данных",
                    "difficulty": "easy",
                },
                {
                    "text": "Какова средняя временная сложность поиска элемента по ключу в словаре dict?",
                    "options": ["O(1)", "O(log n)", "O(n)"],
                    "correct_index": 0,
                    "picker_label": "Сложность",
                    "difficulty": "easy",
                },
                {
                    "text": "Что вернёт срез nums[1:3] для списка nums = [10, 20, 30, 40]?",
                    "options": ["[10, 20, 30]", "[20, 30, 40]", "[20, 30]", "[10, 30]"],
                    "correct_index": 2,
                    "picker_label": None,
                    "difficulty": "medium",
                },
                {
                    "text": "Какой алгоритм сортировки используется во встроенных функциях Python list.sort() и sorted()?",
                    "options": ["QuickSort", "Timsort", "Пузырьковая сортировка"],
                    "correct_index": 1,
                    "picker_label": "Сортировка",
                    "difficulty": "medium",
                },
                {
                    "text": "Какая структура данных классически применяется для обхода графа в ширину (BFS)?",
                    "options": [
                        "Очередь (FIFO / deque)",
                        "Стек (LIFO)",
                        "Бинарное дерево поиска",
                        "Неупорядоченный массив",
                    ],
                    "correct_index": 0,
                    "picker_label": "Графы и очереди",
                    "difficulty": "hard",
                },
                {
                    "text": "Гарантирует ли классический бинарный поиск корректный результат на произвольно перемешанном списке?",
                    "options": [
                        "Да, всегда находит элемент",
                        "Нет, данные должны быть отсортированы",
                    ],
                    "correct_index": 1,
                    "picker_label": None,
                    "difficulty": "hard",
                },
            ],
        }
    )

    bf_long = BattlefieldCreateRequest.model_validate(
        {
            "title": "Длинные ответы: тест вёрстки",
            "description": (
                "Проверка переноса строк, скролла и отсутствия overflow на мобильном экране "
                "при текстах и вариантах, близких к лимитам валидации."
            ),
            "visibility": "public",
            "answer_time_sec": 30,
            "pick_time_sec": 10,
            "scoring_mode": "fixed",
            "max_questions": None,
            "questions": [
                {
                    "text": (
                        "Команда заметила, что запрос к таблице заказов с фильтрацией по статусу, "
                        "дате создания и идентификатору клиента стал выполняться медленнее из-за "
                        "роста объёма данных. Какой подход к индексированию в реляционной базе "
                        "данных лучше всего ускорит этот запрос и не замедлит лишний раз вставку новых строк?"
                    ),
                    "options": [
                        (
                            "Создать один составной B-tree индекс с учётом порядка полей в условии "
                            "отбора и сортировки, поставив сначала колонки с точным равенством по клиенту "
                            "и статусу, а затем диапазон по дате создания, после чего обязательно проверить "
                            "фактический план выполнения запроса на реальных данных."
                        ),
                        (
                            "Добавить отдельные индексы буквально на каждую колонку таблицы заказов без "
                            "анализа частоты фильтров, чтобы планировщик сам комбинировал их при любом "
                            "обращении к таблице, даже если это заметно увеличит расход памяти и замедлит "
                            "каждое обновление и вставку новых записей."
                        ),
                        (
                            "Полностью отказаться от любых индексов в этой таблице и каждый раз выгружать "
                            "все строки заказов целиком в оперативную память приложения, выполняя фильтрацию "
                            "по клиенту, статусу и дате уже внутри цикла на сервере перед отправкой готового "
                            "ответа пользователю по сети."
                        ),
                        (
                            "Перенести все данные о заказах в одно длинное текстовое поле в формате JSON без "
                            "строгих ограничений схемы и выполнять полный перебор нужных записей с помощью "
                            "регулярных выражений по всей таблице при каждом входящем запросе от мобильного "
                            "или веб-клиента приложения."
                        ),
                    ],
                    "correct_index": 0,
                    "picker_label": "Индексы в БД",
                    "difficulty": "hard",
                },
                {
                    "text": (
                        "При нестабильной мобильной связи клиентское приложение может повторно отправить "
                        "один и тот же запрос на создание заказа или списание внутренних монет после сетевого "
                        "обрыва. Какое архитектурное решение на сервере наиболее надёжно защитит пользователей "
                        "от случайных дубликатов и двойного списания баланса?"
                    ),
                    "options": [
                        (
                            "Ограничиться временной блокировкой кнопки отправки только в интерфейсе мобильного "
                            "экрана на пару секунд, не добавляя никаких проверок уникальности операции на стороне "
                            "сервера и не защищая таблицу транзакций ограничениями базы данных при параллельных "
                            "повторных сетевых запросах."
                        ),
                        (
                            "Передавать с клиента уникальный ключ идемпотентности для каждой попытки операции, "
                            "сохранять его в базе данных в рамках одной атомарной транзакции с изменением баланса "
                            "и при повторном запросе с тем же ключом возвращать ранее сохранённый результат без "
                            "повторного списания."
                        ),
                        (
                            "Полностью запретить мобильному приложению автоматически повторять любые сетевые "
                            "запросы при потере сигнала и просить пользователя вручную перепроверять баланс кошелька "
                            "в отдельном окне, а затем при необходимости заново заполнять всю форму с нуля после "
                            "каждого сбоя связи."
                        ),
                        (
                            "Хранить список недавних запросов исключительно в обычном словаре в оперативной памяти "
                            "одного экземпляра сервера без записи в базу данных, полагая, что контейнер никогда не "
                            "перезапустится и второй экземпляр сервиса не примет повторный запрос во время деплоя."
                        ),
                    ],
                    "correct_index": 1,
                    "picker_label": "Идемпотентность API",
                    "difficulty": "medium",
                },
                {
                    "text": (
                        "В высоконагруженном приложении кэш с популярными курсами истекает одновременно для "
                        "тысяч пользователей, из-за чего все запросы резко уходят в базу данных и создают "
                        "лавинообразную нагрузку. Как называется такая проблема и как её грамотно смягчить на бэкенде?"
                    ),
                    "options": [
                        (
                            "Утечка памяти (memory leak): достаточно просто увеличить размер оперативной памяти "
                            "контейнера и никогда не задавать срок жизни TTL для ключей."
                        ),
                        (
                            "Взаимная блокировка (deadlock): нужно отключить кэширование полностью и перевести все "
                            "запросы на прямое последовательное чтение из базы данных."
                        ),
                        (
                            "Лавина промахов кэша (cache stampede): помогают случайный разброс TTL (jitter), "
                            "защита от дублирующих вычислений (singleflight / lock) и фоновое обновление горячих ключей."
                        ),
                        (
                            "Потеря пакетов сети: следует уменьшить тайм-аут клиента до 100 миллисекунд и повторять "
                            "каждый запрос в бесконечном цикле без пауз."
                        ),
                    ],
                    "correct_index": 2,
                    "picker_label": "Перегрузка горячего кэша",
                    "difficulty": "medium",
                },
                {
                    "text": (
                        "Какой HTTP-статус и заголовок сервер должен вернуть клиенту при превышении лимита "
                        "запросов (rate limit), чтобы приложение корректно выждало паузу перед повтором?"
                    ),
                    "options": [
                        "HTTP 200 OK с пустым JSON-телом и заголовком Cache-Control: no-store",
                        "HTTP 404 Not Found с заголовком Location на главную страницу API",
                        "HTTP 500 Internal Server Error с полным стектрейсом Python в теле ответа",
                        "HTTP 429 Too Many Requests с заголовком Retry-After, указывающим время ожидания",
                    ],
                    "correct_index": 3,
                    "picker_label": None,
                    "difficulty": "easy",
                },
            ],
        }
    )

    bf_blitz = BattlefieldCreateRequest.model_validate(
        {
            "title": "Блиц: правда или ложь",
            "description": (
                "Короткий таймер 10 сек и строго 2 варианта ответа на каждом вопросе. "
                "Создан игроком demo2 для проверки запуска чужого публичного поля."
            ),
            "visibility": "public",
            "answer_time_sec": 10,
            "pick_time_sec": 5,
            "scoring_mode": "speed_bonus",
            "max_questions": None,
            "questions": [
                {
                    "text": "HTTP-метод GET считается безопасным и не должен изменять состояние данных на сервере.",
                    "options": ["Правда", "Ложь"],
                    "correct_index": 0,
                    "picker_label": "HTTP",
                    "difficulty": "easy",
                },
                {
                    "text": "Оператор SQL DELETE без условия WHERE удаляет только первую строку таблицы.",
                    "options": ["Правда", "Ложь"],
                    "correct_index": 1,
                    "picker_label": "SQL",
                    "difficulty": "easy",
                },
                {
                    "text": "Команда git status не изменяет файлы в рабочем каталоге и безопасна для запуска в любой момент.",
                    "options": ["Правда", "Ложь"],
                    "correct_index": 0,
                    "picker_label": "Git",
                    "difficulty": "medium",
                },
                {
                    "text": "Протокол WebSocket закрывает TCP-соединение сразу после каждого отправленного сообщения.",
                    "options": ["Правда", "Ложь"],
                    "correct_index": 1,
                    "picker_label": "Сети",
                    "difficulty": "medium",
                },
                {
                    "text": "Индекс базы данных ускоряет чтение по фильтру, но добавляет накладные расходы при записи и обновлении строк.",
                    "options": ["Правда", "Ложь"],
                    "correct_index": 0,
                    "picker_label": None,
                    "difficulty": "hard",
                },
            ],
        }
    )

    bf_private = BattlefieldCreateRequest.model_validate(
        {
            "title": "Черновик только для автора",
            "description": (
                "Приватный шаблон (visibility=code): скрыт от demo2 в scope=public "
                "и недоступен для запуска не-владельцем."
            ),
            "visibility": "code",
            "answer_time_sec": 15,
            "pick_time_sec": 7,
            "scoring_mode": "fixed",
            "max_questions": None,
            "questions": [
                {
                    "text": "Кто может запустить новую комнату для поля битвы с видимостью code?",
                    "options": [
                        "Только владелец поля битвы",
                        "Любой авторизованный пользователь",
                        "Только гости без регистрации",
                    ],
                    "correct_index": 0,
                    "picker_label": "Приватность",
                    "difficulty": "easy",
                },
                {
                    "text": "В какой части JWT-токена хранится срок его действия (claim exp)?",
                    "options": [
                        "В заголовке (Header)",
                        "В криптографической подписи (Signature)",
                        "В полезной нагрузке (Payload)",
                        "В URL-адресе запроса",
                    ],
                    "correct_index": 2,
                    "picker_label": "JWT",
                    "difficulty": "medium",
                },
                {
                    "text": "Какой HTTP-код должен вернуть сервер при попытке не-владельца отредактировать чужое поле битвы?",
                    "options": ["401 Unauthorized", "403 Forbidden", "409 Conflict"],
                    "correct_index": 1,
                    "picker_label": None,
                    "difficulty": "hard",
                },
            ],
        }
    )

    return [
        (DEMO1_EMAIL, bf_python),
        (DEMO1_EMAIL, bf_long),
        (DEMO2_EMAIL, bf_blitz),
        (DEMO1_EMAIL, bf_private),
    ]


def _get_or_create_battlefield(
    db: Session,
    owner: User,
    spec: BattlefieldCreateRequest,
) -> tuple[Battlefield, bool]:
    existing = db.scalar(
        select(Battlefield).where(
            Battlefield.owner_id == owner.id,
            Battlefield.title == spec.title,
        )
    )
    if existing is not None:
        return existing, False

    bf = Battlefield(
        owner_id=owner.id,
        title=spec.title,
        description=spec.description,
        visibility=spec.visibility,
        answer_time_sec=spec.answer_time_sec,
        pick_time_sec=spec.pick_time_sec,
        scoring_mode=spec.scoring_mode,
        max_questions=spec.max_questions,
    )
    db.add(bf)
    db.flush()

    for idx, q in enumerate(spec.questions):
        db.add(
            BattlefieldQuestion(
                battlefield_id=bf.id,
                text=q.text,
                options_json=list(q.options),
                correct_index=q.correct_index,
                picker_label=q.picker_label,
                difficulty=q.difficulty,
                order_index=idx,
            )
        )
    db.flush()
    return bf, True


def _recalculate_course_rating(db: Session, course_id: str) -> None:
    course = db.get(Course, course_id)
    if course is None:
        return
    row = db.execute(
        select(
            func.count(CourseReview.id),
            func.coalesce(func.avg(CourseReview.rating), 0.0),
        ).where(CourseReview.course_id == course_id)
    ).one()
    course.reviews_count = int(row[0] or 0)
    course.average_rating = round(float(row[1] or 0.0), 2)


def _recalculate_course_enrolled_count(db: Session, course_id: str) -> None:
    course = db.get(Course, course_id)
    if course is None:
        return
    course.enrolled_count = int(
        db.scalar(
            select(func.count(CourseEnrollment.id)).where(
                CourseEnrollment.course_id == course_id
            )
        )
        or 0
    )


def seed_demo_data(db: Session | None = None) -> dict[str, int]:
    """Insert demo accounts, courses, Quizlet decks, and battlefields if missing.

    Strictly non-destructive and idempotent: never deletes or overwrites existing rows.
    Does not create bots or fake BattleRoom rows.
    """
    owns_session = db is None
    session = db if db is not None else SessionLocal()

    stats: dict[str, int] = {
        "users_created": 0,
        "courses_created": 0,
        "lessons_created": 0,
        "folders_created": 0,
        "modules_created": 0,
        "terms_created": 0,
        "battlefields_created": 0,
        "battle_questions_created": 0,
    }

    try:
        today = datetime.now(timezone.utc).date()

        # 1. Demo accounts
        demo1, demo1_created = _get_or_create_demo_user(
            session,
            email=DEMO1_EMAIL,
            username="demo1",
            display_name="Demo Host",
            bio="Основной демо-аккаунт автора курсов и хоста онлайн-битв.",
            coins_balance=500,
            xp_total=130,
            current_streak=4,
            longest_streak=4,
            last_study_date=today,
            transactions=[
                (100, "welcome_bonus", "Стартовый бонус при регистрации"),
                (355, "simulated_purchase", "Демо-пополнение баланса для проверки ИИ-генерации"),
                (10, "lesson_reward", "Завершение урока «Переменные, типы данных и f-строки»"),
                (10, "lesson_reward", "Завершение урока «Списки, словари и циклы»"),
                (10, "lesson_reward", "Завершение урока «Высказывания и таблицы истинности»"),
                (15, "streak_bonus", "Ежедневный бонус за серию (4 дн.)"),
            ],
        )
        demo2, demo2_created = _get_or_create_demo_user(
            session,
            email=DEMO2_EMAIL,
            username="demo2",
            display_name="Demo Player",
            bio="Второй демо-игрок для проверки мультиплеера битв и прав доступа.",
            coins_balance=100,
            xp_total=0,
            current_streak=0,
            longest_streak=0,
            last_study_date=None,
            transactions=[
                (100, "welcome_bonus", "Стартовый бонус при регистрации"),
            ],
        )
        stats["users_created"] = int(demo1_created) + int(demo2_created)
        users_by_email = {DEMO1_EMAIL: demo1, DEMO2_EMAIL: demo2}

        # 2. Stepik courses, modules, lessons & partial progress for demo1
        python_spec, algebra_spec = _build_course_specs()
        course_python, python_created, python_lessons = _get_or_create_course(
            session, demo1, python_spec
        )
        course_algebra, algebra_created, algebra_lessons = _get_or_create_course(
            session, demo1, algebra_spec
        )
        stats["courses_created"] = int(python_created) + int(algebra_created)
        if python_created:
            stats["lessons_created"] += course_python.lessons_count
        if algebra_created:
            stats["lessons_created"] += course_algebra.lessons_count

        python_done: list[tuple[Lesson, int, int, int]] = []
        if 1 in python_lessons:
            python_done.append((python_lessons[1], 2, 2, 260))
        if 2 in python_lessons:
            python_done.append((python_lessons[2], 2, 3, 310))
        _ensure_enrollment_and_progress(
            session,
            user=demo1,
            course=course_python,
            completed_lessons=python_done,
            seed_completions=demo1_created or python_created,
        )

        algebra_done: list[tuple[Lesson, int, int, int]] = []
        if 1 in algebra_lessons:
            algebra_done.append((algebra_lessons[1], 2, 2, 240))
        _ensure_enrollment_and_progress(
            session,
            user=demo1,
            course=course_algebra,
            completed_lessons=algebra_done,
            seed_completions=demo1_created or algebra_created,
        )

        if demo1_created or algebra_created:
            existing_bm = session.scalar(
                select(CourseBookmark.id).where(
                    CourseBookmark.user_id == demo1.id,
                    CourseBookmark.course_id == course_algebra.id,
                )
            )
            if existing_bm is None:
                session.add(CourseBookmark(user_id=demo1.id, course_id=course_algebra.id))

        if demo1_created or demo1.last_active_id is None:
            demo1.last_active_type = "course"
            demo1.last_active_id = course_python.id

        # One review from demo2 on Python course (keeps demo2 learning progress strictly zero)
        if python_created or demo2_created:
            existing_review = session.scalar(
                select(CourseReview.id).where(
                    CourseReview.course_id == course_python.id,
                    CourseReview.user_id == demo2.id,
                )
            )
            if existing_review is None:
                session.add(
                    CourseReview(
                        course_id=course_python.id,
                        user_id=demo2.id,
                        rating=5,
                        comment="Короткие и понятные уроки, удобно проходить по 5 минут в день.",
                    )
                )
                session.flush()
                _recalculate_course_rating(session, course_python.id)

        # StudyActivityDay heatmap rows for demo1 (only if none exist yet)
        existing_activity = session.scalar(
            select(StudyActivityDay.id).where(StudyActivityDay.user_id == demo1.id).limit(1)
        )
        if existing_activity is None:
            activity_rows = [
                (today - timedelta(days=6), 0, 6, 0, 4, 15, 0),
                (today - timedelta(days=3), 1, 0, 0, 5, 25, 10),
                (today - timedelta(days=2), 1, 5, 0, 8, 40, 25),
                (today - timedelta(days=1), 0, 7, 1, 6, 25, 15),
                (today, 1, 0, 1, 5, 25, 10),
            ]
            for study_date, lessons_cnt, cards_cnt, fixed_cnt, minutes, xp, coins in activity_rows:
                session.add(
                    StudyActivityDay(
                        user_id=demo1.id,
                        study_date=study_date,
                        lessons_completed=lessons_cnt,
                        cards_reviewed=cards_cnt,
                        mistakes_fixed=fixed_cnt,
                        minutes_spent=minutes,
                        xp_earned=xp,
                        coins_earned=coins,
                    )
                )

        # 3. Quizlet folders, study modules & flashcard terms (owner: demo1)
        folder1_spec = FolderCreateRequest.model_validate(
            {
                "title": "Языки и естественные науки",
                "description": "Публичная папка с наборами английской лексики B1 и терминов биологии.",
                "color_hex": "#0D9488",
                "icon_name": "school",
                "is_public": True,
            }
        )
        folder2_spec = FolderCreateRequest.model_validate(
            {
                "title": "Программирование на Python",
                "description": "Личная папка автора с карточками по структурам данных Python.",
                "color_hex": "#F59E0B",
                "icon_name": "code",
                "is_public": False,
            }
        )
        folder1, f1_created = _get_or_create_folder(session, demo1, folder1_spec)
        folder2, f2_created = _get_or_create_folder(session, demo1, folder2_spec)
        stats["folders_created"] = int(f1_created) + int(f2_created)

        mod_en_spec = ModuleCreateRequest.model_validate(
            {
                "title": "Английский B1: работа и общение",
                "description": "10 практичных слов уровня B1 для рабочих встреч, переписки и проектов.",
                "folder_id": folder1.id,
                "is_public": True,
                "terms": [
                    {"term": "deadline", "definition": "Крайний срок выполнения задачи или проекта."},
                    {
                        "term": "negotiate",
                        "definition": "Вести переговоры, чтобы прийти к взаимовыгодному соглашению по условиям или срокам.",
                    },
                    {"term": "feedback", "definition": "Обратная связь и конструктивный отзыв о работе."},
                    {"term": "reliable", "definition": "Надёжный; человек или система, на которых можно положиться."},
                    {"term": "schedule", "definition": "Расписание, график встреч или план работ по времени."},
                    {
                        "term": "breakthrough",
                        "definition": "Прорыв — важное открытие или резкий шаг вперёд, который помогает решить сложную задачу.",
                    },
                    {"term": "compromise", "definition": "Компромисс; взаимная уступка для разрешения разногласий."},
                    {"term": "efficient", "definition": "Эффективный — дающий высокий результат с минимальными затратами времени и ресурсов."},
                    {"term": "postpone", "definition": "Отложить или перенести событие на более позднюю дату."},
                    {"term": "collaborate", "definition": "Сотрудничать и работать совместно над общей целью."},
                ],
            }
        )
        mod_bio_spec = ModuleCreateRequest.model_validate(
            {
                "title": "Базовые термины биологии",
                "description": "Ключевые понятия клеточной биологии и физиологии для быстрого повторения.",
                "folder_id": folder1.id,
                "is_public": True,
                "terms": [
                    {"term": "Митоз", "definition": "Непрямое деление клетки, при котором образуются две генетически идентичные дочерние клетки."},
                    {"term": "Осмос", "definition": "Переход растворителя через полупроницаемую мембрану в сторону большей концентрации растворённых веществ."},
                    {"term": "Хлоропласт", "definition": "Органоид растительной клетки, в котором происходит фотосинтез."},
                    {"term": "Рибосома", "definition": "Немембранный органоид клетки, отвечающий за синтез белка по матрице мРНК."},
                    {"term": "Гомеостаз", "definition": "Способность живого организма поддерживать постоянство внутренней среды при изменениях снаружи."},
                    {"term": "Фермент", "definition": "Белковый катализатор, ускоряющий биохимические реакции в организме."},
                    {"term": "Ген", "definition": "Участок молекулы ДНК, кодирующий первичную структуру белка или функциональную РНК."},
                    {"term": "АТФ", "definition": "Аденозинтрифосфат — универсальный переносчик и источник энергии в клетке."},
                ],
            }
        )
        mod_py_spec = ModuleCreateRequest.model_validate(
            {
                "title": "Структуры данных Python",
                "description": "Приватный набор с основными встроенными и стандартными коллекциями Python.",
                "folder_id": folder2.id,
                "is_public": False,
                "terms": [
                    {"term": "list", "definition": "Упорядоченный изменяемый список; добавление в конец работает за амортизированное O(1)."},
                    {"term": "tuple", "definition": "Неизменяемый кортеж; занимает меньше памяти, чем список, и может быть ключом словаря."},
                    {"term": "dict", "definition": "Словарь на основе хеш-таблицы, хранящий пары «ключ: значение» с сохранением порядка вставки."},
                    {"term": "set", "definition": "Изменяемое множество уникальных хешируемых элементов для быстрой проверки вхождения."},
                    {"term": "frozenset", "definition": "Неизменяемая версия set; может использоваться как элемент другого множества или ключ dict."},
                    {
                        "term": "collections.deque",
                        "definition": "Двусторонняя очередь с операциями добавления и удаления с обоих концов за O(1).",
                    },
                    {
                        "term": "heapq",
                        "definition": "Модуль для работы с двоичной мин-кучей поверх обычного списка (очередь с приоритетом).",
                    },
                    {
                        "term": "defaultdict",
                        "definition": "Подкласс словаря, автоматически создающий значение по умолчанию при обращении к новому ключу.",
                    },
                    {"term": "Counter", "definition": "Словарь-счётчик для удобного подсчёта частот элементов в последовательности."},
                    {
                        "term": "generator",
                        "definition": "Ленивый итератор на основе yield или (...), который вычисляет элементы по мере запроса.",
                    },
                ],
            }
        )

        mod_en, m_en_created, en_terms = _get_or_create_module(session, demo1, mod_en_spec)
        mod_bio, m_bio_created, bio_terms = _get_or_create_module(session, demo1, mod_bio_spec)
        mod_py, m_py_created, py_terms = _get_or_create_module(session, demo1, mod_py_spec)
        stats["modules_created"] = int(m_en_created) + int(m_bio_created) + int(m_py_created)
        if m_en_created:
            stats["terms_created"] += len(en_terms)
        if m_bio_created:
            stats["terms_created"] += len(bio_terms)
        if m_py_created:
            stats["terms_created"] += len(py_terms)

        def _seed_term_progress_and_favs(
            module: StudyModule,
            terms: list[FlashcardTerm],
            *,
            mastered_idxs: list[int],
            learning_idxs: list[int],
            fav_idxs: list[int],
        ) -> None:
            for idx in mastered_idxs:
                if idx < len(terms):
                    t = terms[idx]
                    exists = session.scalar(
                        select(UserTermProgress.id).where(
                            UserTermProgress.user_id == demo1.id,
                            UserTermProgress.term_id == t.id,
                        )
                    )
                    if exists is None:
                        session.add(
                            UserTermProgress(
                                user_id=demo1.id,
                                module_id=module.id,
                                term_id=t.id,
                                status="mastered",
                                correct_streak=2,
                                mistakes_count=0,
                            )
                        )
            for idx in learning_idxs:
                if idx < len(terms):
                    t = terms[idx]
                    exists = session.scalar(
                        select(UserTermProgress.id).where(
                            UserTermProgress.user_id == demo1.id,
                            UserTermProgress.term_id == t.id,
                        )
                    )
                    if exists is None:
                        session.add(
                            UserTermProgress(
                                user_id=demo1.id,
                                module_id=module.id,
                                term_id=t.id,
                                status="learning",
                                correct_streak=0,
                                mistakes_count=1,
                            )
                        )
            for idx in fav_idxs:
                if idx < len(terms):
                    t = terms[idx]
                    exists = session.scalar(
                        select(FavoriteTerm.id).where(
                            FavoriteTerm.user_id == demo1.id,
                            FavoriteTerm.term_id == t.id,
                        )
                    )
                    if exists is None:
                        session.add(
                            FavoriteTerm(
                                user_id=demo1.id,
                                module_id=module.id,
                                term_id=t.id,
                            )
                        )

        if demo1_created or m_en_created:
            _seed_term_progress_and_favs(
                mod_en,
                en_terms,
                mastered_idxs=[0, 1, 2, 3],
                learning_idxs=[4, 5, 6],
                fav_idxs=[1, 5, 8],
            )
            has_session = session.scalar(
                select(QuizletSessionResult.id).where(
                    QuizletSessionResult.user_id == demo1.id,
                    QuizletSessionResult.module_id == mod_en.id,
                )
            )
            if has_session is None and len(en_terms) >= 7:
                session.add(
                    QuizletSessionResult(
                        user_id=demo1.id,
                        module_id=mod_en.id,
                        mode="flashcards",
                        only_favorites=False,
                        total_cards=len(en_terms),
                        learned_count=7,
                        mistakes_count=2,
                        hard_term_ids=[en_terms[5].id, en_terms[6].id],
                        duration_seconds=185,
                    )
                )

        if demo1_created or m_bio_created:
            _seed_term_progress_and_favs(
                mod_bio,
                bio_terms,
                mastered_idxs=[],
                learning_idxs=[0, 1],
                fav_idxs=[0, 4],
            )

        if demo1_created or m_py_created:
            _seed_term_progress_and_favs(
                mod_py,
                py_terms,
                mastered_idxs=[0, 1, 2],
                learning_idxs=[3, 4],
                fav_idxs=[2, 5],
            )

        # Sample unresolved mistakes for demo1 (only checked by user_id + source_type + prompt)
        if demo1_created or python_created:
            quiz_prompt = "Какие коллекции в Python являются изменяемыми (mutable)?"
            existing_m1 = session.scalar(
                select(UserMistakeItem.id).where(
                    UserMistakeItem.user_id == demo1.id,
                    UserMistakeItem.source_type == "lesson_quiz",
                    UserMistakeItem.prompt == quiz_prompt,
                )
            )
            if existing_m1 is None and 2 in python_lessons:
                session.add(
                    UserMistakeItem(
                        user_id=demo1.id,
                        source_type="lesson_quiz",
                        course_id=course_python.id,
                        lesson_id=python_lessons[2].id,
                        prompt=quiz_prompt,
                        correct_answer="list, dict, set",
                        user_answer="list, tuple",
                        options=["list", "tuple", "dict", "set"],
                        explanation="list, dict и set можно изменять на месте, а tuple неизменяем.",
                        wrong_count=1,
                        is_resolved=False,
                    )
                )

        if demo1_created or m_en_created:
            if len(en_terms) >= 6:
                bt_term = en_terms[5]
                existing_m2 = session.scalar(
                    select(UserMistakeItem.id).where(
                        UserMistakeItem.user_id == demo1.id,
                        UserMistakeItem.source_type == "flashcard",
                        UserMistakeItem.prompt == bt_term.term,
                    )
                )
                if existing_m2 is None:
                    session.add(
                        UserMistakeItem(
                            user_id=demo1.id,
                            source_type="flashcard",
                            module_id=mod_en.id,
                            term_id=bt_term.id,
                            prompt=bt_term.term,
                            correct_answer=bt_term.definition,
                            user_answer="",
                            options=[],
                            explanation="",
                            wrong_count=1,
                            is_resolved=False,
                        )
                    )

        # Initialize achievements for demo1 once
        session.flush()
        has_achievements = session.scalar(
            select(UserAchievement.id).where(UserAchievement.user_id == demo1.id).limit(1)
        )
        if has_achievements is None:
            sync_user_achievements(session, demo1)

        # 4. Battlefields + BattlefieldQuestions (NO bots, NO BattleRoom rows)
        for owner_email, bf_spec in _build_battlefield_specs():
            owner = users_by_email[owner_email]
            _, created = _get_or_create_battlefield(session, owner, bf_spec)
            if created:
                stats["battlefields_created"] += 1
                stats["battle_questions_created"] += len(bf_spec.questions)

        session.commit()
        return stats
    except Exception:
        session.rollback()
        raise
    finally:
        if owns_session:
            session.close()


def cleanup_demo_data(db: Session | None = None) -> dict[str, int]:
    """Delete ONLY demo accounts (demo1/demo2) and records owned by or tied to them."""
    owns_session = db is None
    session = db if db is not None else SessionLocal()

    deleted: dict[str, int] = {
        "users": 0,
        "battle_rooms": 0,
        "battlefields": 0,
        "courses": 0,
        "folders": 0,
        "modules": 0,
    }

    try:
        demo_user_ids = list(
            session.scalars(select(User.id).where(User.email.in_(DEMO_EMAILS)))
        )
        if not demo_user_ids:
            return deleted

        demo_course_ids = list(
            session.scalars(select(Course.id).where(Course.author_id.in_(demo_user_ids)))
        )
        demo_folder_ids = list(
            session.scalars(select(Folder.id).where(Folder.owner_id.in_(demo_user_ids)))
        )
        demo_module_ids = list(
            session.scalars(
                select(StudyModule.id).where(StudyModule.owner_id.in_(demo_user_ids))
            )
        )
        demo_battlefield_ids = list(
            session.scalars(
                select(Battlefield.id).where(Battlefield.owner_id.in_(demo_user_ids))
            )
        )

        room_filters = [BattleRoom.host_id.in_(demo_user_ids)]
        if demo_battlefield_ids:
            room_filters.append(BattleRoom.battlefield_id.in_(demo_battlefield_ids))
        demo_room_ids = list(
            session.scalars(select(BattleRoom.id).where(or_(*room_filters)))
        )

        # Capture unrelated courses that may have ratings/enrollments from demo users
        reviewed_course_ids = set(
            session.scalars(
                select(CourseReview.course_id).where(
                    CourseReview.user_id.in_(demo_user_ids)
                )
            )
        )
        enrolled_course_ids = set(
            session.scalars(
                select(CourseEnrollment.course_id).where(
                    CourseEnrollment.user_id.in_(demo_user_ids)
                )
            )
        )
        demo_course_set = set(demo_course_ids)
        external_reviewed_courses = reviewed_course_ids - demo_course_set
        external_enrolled_courses = enrolled_course_ids - demo_course_set

        # 1-2. Battle rooms & participants
        part_filters = [BattleRoomParticipant.player_id.in_(demo_user_ids)]
        if demo_room_ids:
            part_filters.append(BattleRoomParticipant.room_id.in_(demo_room_ids))
        session.execute(delete(BattleRoomParticipant).where(or_(*part_filters)))

        if demo_room_ids:
            res = session.execute(delete(BattleRoom).where(BattleRoom.id.in_(demo_room_ids)))
            deleted["battle_rooms"] = int(res.rowcount or 0)

        # 3-4. Battlefields & questions
        if demo_battlefield_ids:
            session.execute(
                delete(BattlefieldQuestion).where(
                    BattlefieldQuestion.battlefield_id.in_(demo_battlefield_ids)
                )
            )
            res = session.execute(
                delete(Battlefield).where(Battlefield.id.in_(demo_battlefield_ids))
            )
            deleted["battlefields"] = int(res.rowcount or 0)

        # 5. Mistakes queue
        mistake_filters = [UserMistakeItem.user_id.in_(demo_user_ids)]
        if demo_course_ids:
            mistake_filters.append(UserMistakeItem.course_id.in_(demo_course_ids))
        if demo_module_ids:
            mistake_filters.append(UserMistakeItem.module_id.in_(demo_module_ids))
        session.execute(delete(UserMistakeItem).where(or_(*mistake_filters)))

        # 6-8. Quizlet sessions, progress, favorites, terms & modules
        sess_filters = [QuizletSessionResult.user_id.in_(demo_user_ids)]
        prog_filters = [UserTermProgress.user_id.in_(demo_user_ids)]
        fav_filters = [FavoriteTerm.user_id.in_(demo_user_ids)]
        if demo_module_ids:
            sess_filters.append(QuizletSessionResult.module_id.in_(demo_module_ids))
            prog_filters.append(UserTermProgress.module_id.in_(demo_module_ids))
            fav_filters.append(FavoriteTerm.module_id.in_(demo_module_ids))

        session.execute(delete(QuizletSessionResult).where(or_(*sess_filters)))
        session.execute(delete(UserTermProgress).where(or_(*prog_filters)))
        session.execute(delete(FavoriteTerm).where(or_(*fav_filters)))

        if demo_module_ids:
            session.execute(
                delete(FlashcardTerm).where(FlashcardTerm.module_id.in_(demo_module_ids))
            )
            res = session.execute(
                delete(StudyModule).where(StudyModule.id.in_(demo_module_ids))
            )
            deleted["modules"] = int(res.rowcount or 0)

        # 9-10. Saved folders & folders
        saved_filters = [UserSavedFolder.user_id.in_(demo_user_ids)]
        if demo_folder_ids:
            saved_filters.append(UserSavedFolder.folder_id.in_(demo_folder_ids))
        session.execute(delete(UserSavedFolder).where(or_(*saved_filters)))

        if demo_folder_ids:
            res = session.execute(delete(Folder).where(Folder.id.in_(demo_folder_ids)))
            deleted["folders"] = int(res.rowcount or 0)

        # 11-12. Courses, enrollments, completions, bookmarks & reviews
        comp_filters = [LessonCompletion.user_id.in_(demo_user_ids)]
        enr_filters = [CourseEnrollment.user_id.in_(demo_user_ids)]
        bm_filters = [CourseBookmark.user_id.in_(demo_user_ids)]
        rev_filters = [CourseReview.user_id.in_(demo_user_ids)]
        if demo_course_ids:
            comp_filters.append(LessonCompletion.course_id.in_(demo_course_ids))
            enr_filters.append(CourseEnrollment.course_id.in_(demo_course_ids))
            bm_filters.append(CourseBookmark.course_id.in_(demo_course_ids))
            rev_filters.append(CourseReview.course_id.in_(demo_course_ids))

        session.execute(delete(LessonCompletion).where(or_(*comp_filters)))
        session.execute(delete(CourseEnrollment).where(or_(*enr_filters)))
        session.execute(delete(CourseBookmark).where(or_(*bm_filters)))
        session.execute(delete(CourseReview).where(or_(*rev_filters)))

        if demo_course_ids:
            session.execute(delete(Lesson).where(Lesson.course_id.in_(demo_course_ids)))
            session.execute(
                delete(CourseModule).where(CourseModule.course_id.in_(demo_course_ids))
            )
            res = session.execute(delete(Course).where(Course.id.in_(demo_course_ids)))
            deleted["courses"] = int(res.rowcount or 0)

        # 13-14. User-scoped records & demo users
        session.execute(
            delete(UserAchievement).where(UserAchievement.user_id.in_(demo_user_ids))
        )
        session.execute(
            delete(StudyActivityDay).where(StudyActivityDay.user_id.in_(demo_user_ids))
        )
        session.execute(
            delete(CoinTransaction).where(CoinTransaction.user_id.in_(demo_user_ids))
        )
        res = session.execute(delete(User).where(User.id.in_(demo_user_ids)))
        deleted["users"] = int(res.rowcount or 0)

        session.flush()
        for ext_course_id in external_reviewed_courses:
            _recalculate_course_rating(session, ext_course_id)
        for ext_course_id in external_enrolled_courses:
            _recalculate_course_enrolled_count(session, ext_course_id)

        session.commit()
        return deleted
    except Exception:
        session.rollback()
        raise
    finally:
        if owns_session:
            session.close()


def _cli() -> None:
    parser = argparse.ArgumentParser(
        description="Seed or clean up idempotent local demo data for Microstep API."
    )
    parser.add_argument(
        "--cleanup",
        action="store_true",
        help="Remove ONLY demo1/demo2 accounts and their related records.",
    )
    args = parser.parse_args()

    Base.metadata.create_all(bind=engine)
    run_safe_schema_migrations(engine)

    if args.cleanup:
        result = cleanup_demo_data()
        print(f"Cleanup completed: {result}")
    else:
        result = seed_demo_data()
        print(f"Seed completed: {result}")


if __name__ == "__main__":
    _cli()
