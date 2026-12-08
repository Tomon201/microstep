from app.schemas.quizlet import ParsedCardPreviewItem, SmartImportPreviewResponse


def parse_smart_import_text(
    raw_text: str,
    term_delimiter: str = "[niko]",
    card_delimiter: str = "\n",
) -> SmartImportPreviewResponse:
    normalized = raw_text.replace("\r\n", "\n").replace("\r", "\n")
    actual_card_delim = "\n" if card_delimiter in {"\\n", "\n", "\r\n"} else card_delimiter
    actual_term_delim = "\t" if term_delimiter == "\\t" else term_delimiter

    chunks = normalized.split(actual_card_delim)
    cards: list[ParsedCardPreviewItem] = []
    skipped: list[str] = []

    for chunk in chunks:
        line = chunk.strip()
        if not line:
            continue
        if actual_term_delim not in line:
            skipped.append(line)
            continue
        term_part, def_part = line.split(actual_term_delim, 1)
        term_clean = term_part.strip()
        def_clean = def_part.strip()
        if not term_clean or not def_clean:
            skipped.append(line)
            continue
        cards.append(ParsedCardPreviewItem(term=term_clean, definition=def_clean))

    return SmartImportPreviewResponse(
        parsed_count=len(cards),
        skipped_lines=skipped,
        cards=cards,
    )
