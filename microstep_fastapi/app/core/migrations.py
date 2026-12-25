from sqlalchemy import inspect, text
from sqlalchemy.engine import Engine

# Declarative list of (table_name, column_name, pg_ddl, sqlite_ddl)
_V11_COLUMN_MIGRATIONS: list[tuple[str, str, str, str]] = [
    ("users", "is_guest", "BOOLEAN NOT NULL DEFAULT FALSE", "BOOLEAN NOT NULL DEFAULT 0"),
    ("courses", "is_draft", "BOOLEAN NOT NULL DEFAULT FALSE", "BOOLEAN NOT NULL DEFAULT 0"),
    ("courses", "enrolled_count", "INTEGER NOT NULL DEFAULT 0", "INTEGER NOT NULL DEFAULT 0"),
    ("lessons", "module_id", "VARCHAR(36) NULL", "VARCHAR(36) NULL"),
    ("lessons", "lesson_type", "VARCHAR(24) NOT NULL DEFAULT 'theory'", "VARCHAR(24) NOT NULL DEFAULT 'theory'"),
    ("lessons", "video_url", "VARCHAR(512) NULL", "VARCHAR(512) NULL"),
    ("lessons", "examples", "JSON NOT NULL DEFAULT '[]'::json", "JSON NOT NULL DEFAULT '[]'"),
    ("folders", "color_hex", "VARCHAR(16) NOT NULL DEFAULT '#0D9488'", "VARCHAR(16) NOT NULL DEFAULT '#0D9488'"),
    ("folders", "icon_name", "VARCHAR(32) NOT NULL DEFAULT 'folder'", "VARCHAR(32) NOT NULL DEFAULT 'folder'"),
]


def run_safe_schema_migrations(engine: Engine) -> list[str]:
    """Safely add missing v11 columns to existing Neon Postgres or SQLite tables."""
    inspector = inspect(engine)
    dialect = engine.dialect.name
    applied: list[str] = []

    columns_cache: dict[str, set[str]] = {}
    statements: list[tuple[str, str]] = []

    for table_name, col_name, pg_ddl, sqlite_ddl in _V11_COLUMN_MIGRATIONS:
        if not inspector.has_table(table_name):
            continue
        if table_name not in columns_cache:
            columns_cache[table_name] = {c["name"] for c in inspector.get_columns(table_name)}
        existing_cols = columns_cache[table_name]
        if col_name in existing_cols:
            continue

        if dialect == "postgresql":
            ddl = f"ALTER TABLE {table_name} ADD COLUMN IF NOT EXISTS {col_name} {pg_ddl}"
        else:
            ddl = f"ALTER TABLE {table_name} ADD COLUMN {col_name} {sqlite_ddl}"
        statements.append((f"{table_name}.{col_name}", ddl))

    if statements:
        with engine.begin() as conn:
            for label, ddl in statements:
                conn.execute(text(ddl))
                applied.append(label)

    return applied
