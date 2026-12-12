import re
from app.schemas.quizlet import ParsedCardPreviewItem, SmartImportPreviewResponse

_PREFIX_RE = re.compile(r"^\s*(?:\d+[\.\)]\s+|[-•*▪▫]\s+)")
_WHITESPACE_RE = re.compile(r"[ \t]+")
_STANDARD_DELIMS = {"—", "–", "-", "|", "\t"}


def _clean_line(line: str) -> str:
    stripped = _PREFIX_RE.sub("", line.strip())
    return _WHITESPACE_RE.sub(" ", stripped).strip()


def _split_term_definition(line: str, actual_term_delim: str, smart_cleanup: bool) -> tuple[str, str] | None:
    if actual_term_delim in line:
        t_part, d_part = line.split(actual_term_delim, 1)
        return t_part.strip(), d_part.strip()

    if smart_cleanup and actual_term_delim in _STANDARD_DELIMS:
        for sep in (" — ", " – ", " - ", "—", "–", "|", "\t", " -", "- "):
            if sep in line:
                t_part, d_part = line.split(sep, 1)
                return t_part.strip(), d_part.strip()

    return None


def parse_smart_import_text(
    raw_text: str,
    term_delimiter: str = "[niko]",
    card_delimiter: str = "\n",
    smart_cleanup: bool = True,
) -> SmartImportPreviewResponse:
    normalized = raw_text.replace("\r\n", "\n").replace("\r", "\n")
    actual_card_delim = "\n" if card_delimiter in {"\\n", "\n", "\r\n"} else card_delimiter
    actual_term_delim = "\t" if term_delimiter == "\\t" else term_delimiter

    chunks = normalized.split(actual_card_delim)
    cards: list[ParsedCardPreviewItem] = []
    skipped: list[str] = []

    for chunk in chunks:
        line = _clean_line(chunk) if smart_cleanup else chunk.strip()
        if not line:
            continue
        pair = _split_term_definition(line, actual_term_delim, smart_cleanup)
        if pair is None:
            skipped.append(line)
            continue
        term_clean, def_clean = pair
        if not term_clean or not def_clean:
            skipped.append(line)
            continue
        cards.append(ParsedCardPreviewItem(term=term_clean, definition=def_clean))

    return SmartImportPreviewResponse(
        parsed_count=len(cards),
        skipped_lines=skipped,
        cards=cards,
    )
