#!/usr/bin/env python3
"""Turn a pg_dump data file into SQL that loads it into the new schema (scripts/migrations/001-005).

Reads the COPY blocks of a `pg_dump --data-only` file, leaves out the tables and columns the new
schema dropped, and writes them in foreign-key order inside one transaction, followed by a row-count
check. Nothing else in the dump (SET lines, sequences) is copied.

    python3 scripts/db/load_backup.py ~/my-work/backups/dayflow/2026-12-07/data.sql > load.sql
    psql -v ON_ERROR_STOP=1 -f load.sql      # with PGHOST / PGUSER / ... set, on the NEW database
"""

import re
import sys

# Parents before children, so every foreign key finds its row.
LOAD_ORDER = [
    "profiles", "user_settings", "clients", "client_conversation_messages", "projects",
    "project_reference_links", "notes", "note_reference_links", "tasks", "todos", "reminders",
    "notifications", "client_activity_tasks", "client_activity_meetings", "client_activity_calls",
]
DROPPED_TABLES = {"reminder_occurrences", "expo_push_tokens"}
DROPPED_COLUMNS = {
    "profiles": {"theme_preference"},
    "clients": {"portal_enabled"},
    "reminders": {"status", "category"},
}
COPY_LINE = re.compile(r"^COPY public\.(\w+) \((.+)\) FROM stdin;$")


def read_blocks(path: str) -> dict[str, tuple[list[str], list[str]]]:
    """Table name -> (column names, data rows) for every COPY block in the dump."""
    blocks: dict[str, tuple[list[str], list[str]]] = {}
    with open(path, encoding="utf-8") as dump:
        lines = iter(dump.read().split("\n"))
    for line in lines:
        match = COPY_LINE.match(line)
        if not match:
            continue
        table, columns = match.group(1), [c.strip() for c in match.group(2).split(",")]
        rows = []
        for row in lines:
            if row == "\\.":
                break
            rows.append(row)
        blocks[table] = (columns, rows)
    return blocks


def keep_columns(table: str, columns: list[str], rows: list[str]) -> tuple[list[str], list[str]]:
    """Drop removed columns. COPY text separates fields with a real tab; tabs inside values are \\t."""
    dropped = DROPPED_COLUMNS.get(table, set())
    keep = [i for i, name in enumerate(columns) if name not in dropped]
    new_rows = ["\t".join(row.split("\t")[i] for i in keep) for row in rows]
    return [columns[i] for i in keep], new_rows


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("usage: load_backup.py <data.sql>")
    blocks = read_blocks(sys.argv[1])
    unknown = set(blocks) - set(LOAD_ORDER) - DROPPED_TABLES
    if unknown:
        sys.exit(f"Dump has tables this script does not know: {sorted(unknown)}")

    out = ["\\set ON_ERROR_STOP on", "begin;"]
    for table in LOAD_ORDER:
        if table not in blocks:
            continue
        columns, rows = keep_columns(table, *blocks[table])
        out.append(f"COPY public.{table} ({', '.join(columns)}) FROM stdin;")
        out.extend(rows)
        out.append("\\.")
    out.append("commit;")
    out.append("-- Row counts: compare with row-counts.txt next to the backup.")
    counts = " union all\n".join(f"select '{t}' as table_name, count(*) from public.{t}" for t in LOAD_ORDER)
    out.append(counts + ";")
    print("\n".join(out))


if __name__ == "__main__":
    main()
