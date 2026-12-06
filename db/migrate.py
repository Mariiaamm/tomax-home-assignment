"""Apply SQL migrations to a local SQLite database.

Usage:
    python db/migrate.py                 # create or update db/qa_import.db
    python db/migrate.py --reset         # delete the database and rebuild it
    python db/migrate.py --db other.db   # use a different database file

Migrations are the *.sql files in db/migrations, applied in filename order.
Each one runs in its own transaction and is recorded in schema_migrations,
so running the script again only applies new files.
"""

import argparse
import sqlite3
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MIGRATIONS_DIR = HERE / "migrations"
DEFAULT_DB = HERE / "qa_import.db"
TABLES = ["tenants", "users", "import_jobs", "import_rows", "welcome_emails"]


def connect(db_path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(db_path, isolation_level=None)
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute(
        """CREATE TABLE IF NOT EXISTS schema_migrations (
               version    TEXT PRIMARY KEY,
               applied_at TEXT NOT NULL DEFAULT (datetime('now'))
           )"""
    )
    return conn


def apply_migrations(conn: sqlite3.Connection) -> list[str]:
    applied = {row[0] for row in conn.execute("SELECT version FROM schema_migrations")}
    newly_applied = []

    for path in sorted(MIGRATIONS_DIR.glob("*.sql")):
        version = path.stem
        if version in applied:
            continue
        sql = path.read_text(encoding="utf-8")
        try:
            conn.execute("BEGIN")
            # executescript() would commit first, so run statements one by one.
            for statement in split_statements(sql):
                conn.execute(statement)
            conn.execute("INSERT INTO schema_migrations (version) VALUES (?)", (version,))
            conn.execute("COMMIT")
        except sqlite3.Error as exc:
            conn.execute("ROLLBACK")
            sys.exit(f"Migration {path.name} failed and was rolled back: {exc}")
        newly_applied.append(path.name)

    return newly_applied


def split_statements(sql: str) -> list[str]:
    """Split a script into complete statements using sqlite3.complete_statement."""
    statements, buffer = [], ""
    for line in sql.splitlines(keepends=True):
        buffer += line
        if sqlite3.complete_statement(buffer):
            if buffer.strip():
                statements.append(buffer)
            buffer = ""
    if buffer.strip() and not all(
        l.strip().startswith("--") or not l.strip() for l in buffer.splitlines()
    ):
        raise sqlite3.Error(f"Incomplete SQL statement: {buffer.strip()[:80]}")
    return statements


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--db", type=Path, default=DEFAULT_DB, help="SQLite database file")
    parser.add_argument("--reset", action="store_true", help="delete the database before migrating")
    args = parser.parse_args()

    if args.reset and args.db.exists():
        args.db.unlink()
        print(f"Deleted {args.db}")

    conn = connect(args.db)
    newly_applied = apply_migrations(conn)

    if newly_applied:
        print("Applied: " + ", ".join(newly_applied))
    else:
        print("Database is up to date.")

    print(f"\nDatabase: {args.db}")
    for table in TABLES:
        count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"  {table:<15} {count} rows")
    conn.close()


if __name__ == "__main__":
    main()
