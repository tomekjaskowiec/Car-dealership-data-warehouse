"""Shared helpers for the ETL runner scripts."""
import os
from pathlib import Path

import psycopg2

BASE_DIR = Path(__file__).resolve().parents[1]

DB = {
    "host": os.getenv("PGHOST", "localhost"),
    "port": int(os.getenv("PGPORT", "5432")),
    "dbname": os.getenv("PGDATABASE", "setup_test"),
    "user": os.getenv("PGUSER", "postgres"),
    "password": os.getenv("PGPASSWORD", "postgres"),
}


def connect(autocommit=True):
    conn = psycopg2.connect(**DB)
    conn.autocommit = autocommit
    return conn


def print_notices(conn):
    for notice in conn.notices:
        print(notice.strip())
    conn.notices.clear()


def run_file(conn, cur, file, replacements=None):
    """Execute a SQL file given as a path relative to the repository root.

    `replacements` is an optional {old: new} dict applied to the SQL text first.
    """
    path = BASE_DIR / file

    if not path.exists():
        raise FileNotFoundError(f"File not found: {path}")

    sql = path.read_text(encoding="utf-8-sig")
    for old, new in (replacements or {}).items():
        sql = sql.replace(old, new)
    if sql.strip():
        cur.execute(sql)
        print_notices(conn)
