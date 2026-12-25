import asyncio
import json
import threading
import time
from typing import Any

import httpx
from fastapi import HTTPException, status
from pydantic import ValidationError
from sqlalchemy import select, update
from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.user import CoinTransaction, User
from app.schemas.battles import (
    BattleQuestionInput,
    GenerateBattleQuestionsRequest,
    GenerateBattleQuestionsResponse,
    MIN_BATTLEFIELD_QUESTIONS,
    OPTION_MAX_CHARS,
    OPTION_MAX_COUNT,
    OPTION_MAX_WORDS,
    OPTION_MIN_COUNT,
    PICKER_LABEL_MAX_CHARS,
    PICKER_LABEL_MAX_WORDS,
    QUESTION_MAX_CHARS,
    QUESTION_MAX_WORDS,
)
from app.services.ai_generator import _strip_json_fences

_guard_lock = threading.Lock()
_active_users: set[str] = set()
_last_call_monotonic: dict[str, float] = {}

_COMPACT_SYSTEM_PROMPT = (
    'Output ONLY a raw JSON array (no markdown, no prose) of quiz objects: '
    '[{"text":str,"options":[str],"correct_index":int,"difficulty":"easy"|"medium"|"hard","picker_label":str}]. '
    "Keep questions brief (1-2 short sentences, <=300 chars, <=40 words), "
    "options concise and unique (<=150 chars), "
    "picker_label 1-2 words (<=20 chars) hinting subtopic without spoiling answer."
)


def is_battle_ai_available() -> bool:
    return bool(settings.ai_api_key or settings.ai_local_fallback)


def reset_battle_ai_rate_limits() -> None:
    """Clears in-memory per-user AI concurrency and cooldown state (useful for tests)."""
    with _guard_lock:
        _active_users.clear()
        _last_call_monotonic.clear()


def _clip_words_and_chars(raw: str, max_chars: int, max_words: int) -> str:
    words = raw.strip().split()
    if not words:
        return ""
    if len(words) > max_words:
        words = words[:max_words]
    text = " ".join(words)
    if len(text) <= max_chars:
        return text
    # Trim cleanly to max_chars without trailing partial whitespace
    clipped = text[:max_chars].rstrip()
    if " " in clipped and len(clipped) > max_chars // 2:
        clipped_word = clipped.rsplit(" ", 1)[0].rstrip()
        if clipped_word:
            return clipped_word
    return clipped


def _build_chat_completion_body(model: str, messages: list[dict[str, str]], max_out: int) -> dict[str, Any]:
    m = model.strip().lower()
    body: dict[str, Any] = {
        "model": model,
        "messages": messages,
    }
    if m.startswith(("o1", "o3", "o4", "gpt-5")):
        body["max_completion_tokens"] = max_out
        body["reasoning_effort"] = "low"
    elif "gemini-2.5" in m or "gemini-3" in m:
        body["max_tokens"] = max_out
        body["temperature"] = 0.4
        body["reasoning_effort"] = "low"
    else:
        body["max_tokens"] = max_out
        body["temperature"] = 0.4
    return body


def _parse_and_filter_questions(
    raw_content: str,
    req: GenerateBattleQuestionsRequest,
) -> list[BattleQuestionInput]:
    cleaned = _strip_json_fences(raw_content)
    parsed: Any = json.loads(cleaned)
    if isinstance(parsed, dict):
        if isinstance(parsed.get("questions"), list):
            parsed = parsed["questions"]
        elif isinstance(parsed.get("items"), list):
            parsed = parsed["items"]
    if not isinstance(parsed, list):
        raise ValueError("Expected JSON array of questions")

    target_opt_count = min(OPTION_MAX_COUNT, max(OPTION_MIN_COUNT, req.options_count))
    valid_questions: list[BattleQuestionInput] = []
    seen_texts: set[str] = set()

    for item in parsed:
        if len(valid_questions) >= req.question_count:
            break
        if not isinstance(item, dict):
            continue

        raw_text = item.get("text")
        if not isinstance(raw_text, str):
            continue
        text = _clip_words_and_chars(raw_text, QUESTION_MAX_CHARS, QUESTION_MAX_WORDS)
        if not text:
            continue
        text_key = text.lower()
        if text_key in seen_texts:
            continue

        raw_options = item.get("options")
        raw_correct = item.get("correct_index")
        if (
            not isinstance(raw_options, list)
            or not isinstance(raw_correct, int)
            or isinstance(raw_correct, bool)
            or not (0 <= raw_correct < len(raw_options))
        ):
            continue

        # Normalize, clip, and deduplicate options while tracking the correct option
        correct_raw_value = raw_options[raw_correct]
        if not isinstance(correct_raw_value, str):
            continue
        correct_clipped = _clip_words_and_chars(correct_raw_value, OPTION_MAX_CHARS, OPTION_MAX_WORDS)
        if not correct_clipped:
            continue

        deduped_options: list[str] = []
        seen_opts: set[str] = set()
        mapped_correct_idx: int | None = None
        for idx, opt_raw in enumerate(raw_options):
            if not isinstance(opt_raw, str):
                continue
            opt = _clip_words_and_chars(opt_raw, OPTION_MAX_CHARS, OPTION_MAX_WORDS)
            if not opt or opt in seen_opts:
                if idx == raw_correct and opt == correct_clipped and opt in seen_opts:
                    mapped_correct_idx = deduped_options.index(opt)
                continue
            if idx == raw_correct:
                mapped_correct_idx = len(deduped_options)
            seen_opts.add(opt)
            deduped_options.append(opt)

        if mapped_correct_idx is None or len(deduped_options) < OPTION_MIN_COUNT:
            continue

        if len(deduped_options) > target_opt_count:
            correct_val = deduped_options[mapped_correct_idx]
            others = [o for i, o in enumerate(deduped_options) if i != mapped_correct_idx]
            trimmed = others[: target_opt_count - 1]
            insert_pos = min(mapped_correct_idx, len(trimmed))
            trimmed.insert(insert_pos, correct_val)
            deduped_options = trimmed
            mapped_correct_idx = insert_pos

        raw_diff = item.get("difficulty")
        if raw_diff in {"easy", "medium", "hard"}:
            difficulty = raw_diff
        elif req.difficulty in {"easy", "medium", "hard"}:
            difficulty = req.difficulty
        else:
            difficulty = "medium"

        raw_label = item.get("picker_label")
        picker_label: str | None = None
        if isinstance(raw_label, str):
            clipped_label = _clip_words_and_chars(raw_label, PICKER_LABEL_MAX_CHARS, PICKER_LABEL_MAX_WORDS)
            picker_label = clipped_label or None

        try:
            validated = BattleQuestionInput.model_validate(
                {
                    "text": text,
                    "options": deduped_options,
                    "correct_index": mapped_correct_idx,
                    "picker_label": picker_label,
                    "difficulty": difficulty,
                }
            )
        except ValidationError:
            continue

        seen_texts.add(text_key)
        valid_questions.append(validated)

    return valid_questions


def _build_local_fallback_battle_questions(req: GenerateBattleQuestionsRequest) -> list[BattleQuestionInput]:
    topic = req.topic.strip()
    diff_cycle = ["easy", "medium", "hard"]
    results: list[BattleQuestionInput] = []

    for idx in range(req.question_count):
        n = idx + 1
        diff = diff_cycle[idx % 3] if req.difficulty == "mixed" else req.difficulty
        correct_idx = idx % req.options_count

        if req.language == "kk":
            text = _clip_words_and_chars(
                f"«{topic}» тақырыбы бойынша #{n} сұрақ: дұрыс тұжырым қайсы?",
                QUESTION_MAX_CHARS,
                QUESTION_MAX_WORDS,
            )
            label = _clip_words_and_chars(f"Бөлім {n}", PICKER_LABEL_MAX_CHARS, PICKER_LABEL_MAX_WORDS)
            correct_opt = f"Дұрыс жауап #{n}"
            wrong_pool = [f"Қате нұсқа A{n}", f"Қате нұсқа B{n}", f"Қате нұсқа C{n}"]
        elif req.language == "en":
            text = _clip_words_and_chars(
                f"Question #{n} on {topic}: which statement is correct?",
                QUESTION_MAX_CHARS,
                QUESTION_MAX_WORDS,
            )
            label = _clip_words_and_chars(f"Part {n}", PICKER_LABEL_MAX_CHARS, PICKER_LABEL_MAX_WORDS)
            correct_opt = f"Correct answer #{n}"
            wrong_pool = [f"Distractor A{n}", f"Distractor B{n}", f"Distractor C{n}"]
        else:
            text = _clip_words_and_chars(
                f"Вопрос #{n} по теме «{topic}»: какой вариант верный?",
                QUESTION_MAX_CHARS,
                QUESTION_MAX_WORDS,
            )
            label = _clip_words_and_chars(f"Тема {n}", PICKER_LABEL_MAX_CHARS, PICKER_LABEL_MAX_WORDS)
            correct_opt = f"Верный ответ #{n}"
            wrong_pool = [f"Неверный вариант A{n}", f"Неверный вариант B{n}", f"Неверный вариант C{n}"]

        options: list[str] = []
        wrong_i = 0
        for opt_pos in range(req.options_count):
            if opt_pos == correct_idx:
                options.append(correct_opt)
            else:
                options.append(wrong_pool[wrong_i])
                wrong_i += 1

        results.append(
            BattleQuestionInput.model_validate(
                {
                    "text": text,
                    "options": options,
                    "correct_index": correct_idx,
                    "picker_label": label,
                    "difficulty": diff,
                }
            )
        )

    return results


def _refund_coins(bind: Any, user_id: str, cost: int, topic: str) -> None:
    if cost <= 0:
        return
    with Session(bind=bind, autocommit=False, autoflush=False) as refund_db:
        try:
            refund_db.execute(
                update(User)
                .where(User.id == user_id)
                .values(coins_balance=User.coins_balance + cost)
            )
            refund_db.add(
                CoinTransaction(
                    user_id=user_id,
                    amount=cost,
                    tx_type="battle_ai_refund",
                    description=f"Battle AI refund: {topic[:80]}",
                )
            )
            refund_db.commit()
        except Exception:
            refund_db.rollback()
            raise


async def _call_llm_single_shot(req: GenerateBattleQuestionsRequest) -> list[BattleQuestionInput]:
    user_parts = [f"topic={req.topic}"]
    if req.description:
        user_parts.append(f"desc={req.description[:250]}")
    user_parts.extend(
        [
            f"count={req.question_count}",
            f"options_per_question={req.options_count}",
            f"difficulty={req.difficulty}",
            f"lang={req.language}",
        ]
    )
    user_prompt = "\n".join(user_parts)
    max_out = min(2800, req.question_count * 240 + 200)

    endpoint = f"{settings.ai_base_url.rstrip('/')}/chat/completions"
    headers = {
        "Authorization": f"Bearer {settings.ai_api_key}",
        "Content-Type": "application/json",
    }
    body = _build_chat_completion_body(
        model=settings.ai_model,
        messages=[
            {"role": "system", "content": _COMPACT_SYSTEM_PROMPT},
            {"role": "user", "content": user_prompt},
        ],
        max_out=max_out,
    )

    async with httpx.AsyncClient(timeout=25.0) as client:
        resp = await client.post(endpoint, headers=headers, json=body)
        resp.raise_for_status()
        data = resp.json()

    raw_content = data["choices"][0]["message"]["content"]
    if not isinstance(raw_content, str) or not raw_content.strip():
        raise ValueError("Empty LLM content")

    return _parse_and_filter_questions(raw_content, req)


async def generate_battle_questions_with_billing(
    db: Session,
    user_id: str,
    req: GenerateBattleQuestionsRequest,
) -> GenerateBattleQuestionsResponse:
    if not is_battle_ai_available():
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="error_ai_unavailable",
        )

    now_mono = time.monotonic()
    with _guard_lock:
        if user_id in _active_users:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="error_ai_busy",
            )
        last_ts = _last_call_monotonic.get(user_id)
        if last_ts is not None and (now_mono - last_ts) < settings.battle_ai_cooldown_sec:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="error_ai_rate_limited",
            )
        _active_users.add(user_id)

    charged = False
    refunded = False
    cost = max(0, settings.battle_ai_gen_cost)
    db_bind = db.get_bind()
    try:
        if cost > 0:
            res = db.execute(
                update(User)
                .where(User.id == user_id, User.coins_balance >= cost)
                .values(coins_balance=User.coins_balance - cost)
            )
            if res.rowcount == 0:
                db.rollback()
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="error_insufficient_balance",
                )
            db.add(
                CoinTransaction(
                    user_id=user_id,
                    amount=-cost,
                    tx_type="battle_ai_generation",
                    description=f"Battle AI questions ({req.question_count}): {req.topic[:80]}",
                )
            )
            db.commit()
            charged = True

        with _guard_lock:
            _last_call_monotonic[user_id] = time.monotonic()

        try:
            if not settings.ai_api_key and settings.ai_local_fallback:
                valid_questions = _build_local_fallback_battle_questions(req)
            else:
                valid_questions = await _call_llm_single_shot(req)
        except BaseException as exc:
            if charged and not refunded:
                refunded = True
                _refund_coins(db_bind, user_id, cost, req.topic)
            if isinstance(exc, (asyncio.CancelledError, KeyboardInterrupt, SystemExit)):
                raise
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="error_ai_generation_failed",
            ) from exc

        if len(valid_questions) < MIN_BATTLEFIELD_QUESTIONS:
            if charged and not refunded:
                refunded = True
                _refund_coins(db_bind, user_id, cost, req.topic)
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="error_ai_generation_failed",
            )

        db.expire_all()
        balance_after = int(db.scalar(select(User.coins_balance).where(User.id == user_id)) or 0)
        return GenerateBattleQuestionsResponse(
            questions=valid_questions,
            cost_charged=cost,
            balance_after=balance_after,
        )
    finally:
        with _guard_lock:
            _active_users.discard(user_id)
