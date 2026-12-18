# Database — DayFlow

One Supabase project for web, desktop and mobile. **Apps never change the database.** They only read and write existing tables. Schema changes happen only when the owner asks, as a numbered migration applied through the Supabase MCP connector ([Applying migrations](#applying-migrations)). See [RULES.md](./RULES.md).

## Model

```text
profiles
  ├── projects (user_id, project_for, is_active)
  │     ├── notes → note_reference_links
  │     ├── project_reference_links
  │     └── client_activity_tasks | client_activity_meetings | client_activity_calls  (raised_by)
  ├── clients (owner_user_id, auth_user_id, email)
  │     └── client_conversation_messages
  ├── tasks, todos
  ├── reminders
  ├── notifications
  └── user_settings
```

| Field | Meaning |
|-------|---------|
| `project_for` | `null` = personal; client UUID = client project |
| `is_active` | Active / inactive (no archive) |
| `raised_by` | `workspace` or `client` |
| `owner_user_id` | Workspace owner of a client |

Column selects: `apps/web/src/services/supabase/db.ts`. Mobile will keep its own names in Dart when it connects.

## Client portal

Clients never own `projects`. Access only through:

- `link_client_portal_user()` — link login email to a `clients` row
- `fetch_client_portal_projects()` — projects shared with the client
- `client_portal_can_access_project(uuid)` — per-project check

Clients read activities on accessible projects and write only with `raised_by = 'client'`. Never grant `SELECT` on `auth.users`.

## Contract (do not change from app work)

**Storage:** bucket `note-images` (images inside notes; links are stored in `notes.body` as Markdown)

**Tables:** `profiles`, `projects`, `notes`, `note_reference_links`, `project_reference_links`, `clients`, `client_conversation_messages`, `tasks`, `todos`, `reminders`, `notifications`, `client_activity_tasks`, `client_activity_meetings`, `client_activity_calls`, `user_settings`

**RPCs / triggers:** `link_client_portal_user`, `fetch_client_portal_projects`, `client_portal_can_access_project`, `client_portal_session_email`, `client_portal_resolved_email`, `handle_new_user`, `handle_updated_at`

**Migrations:** `scripts/migrations/001`–`006` are the whole schema, readable top to bottom; a new database runs them in order. `006` adds the public `note-images` Storage bucket (5 MB, PNG/JPEG/GIF/WebP; signed-in users upload to and delete from only their own `<user id>/` folder); the owner had it applied on 2026-12-08. New migrations continue from `007`, append-only; never edit an applied file. The older 001–043 chain is in git history.

## Applying migrations

Schema changes happen only when the owner asks for them. Agents apply them through the **Supabase MCP connector**; there is no Drizzle, Prisma or Supabase CLI migration setup in this repo.

1. Write the SQL as the next numbered file in `scripts/migrations/` (`007_<what_it_does>.sql`, then `008`, …). Keep it minimal and additive; never edit an applied file.
2. Before anything destructive (dropping or rewriting columns, tables or data), the owner takes a backup (see below).
3. Inspect first with `execute_sql` (read-only queries) so names and current state are known.
4. Apply with the connector's `apply_migration` on project `woitixlwfncszdmapqll` (DayFlow; the other project in the account is unrelated). Use the file name without `.sql` as the migration name and the file's SQL as the query.
5. Verify with `execute_sql` that the change is live (tables, columns, policies, buckets) and report what you checked.
6. The connector sometimes times out. A timeout does not mean nothing happened: check with `execute_sql` before retrying, and retry only if the change is not there.
7. Update this file (contract, storage, migration list) and the app's MEMORY when a migration lands.

Applied through the connector so far: `006_note_images` (2026-12-08).

## Backups

Taken by the owner before any schema change with `pg_dump` (`full.dump` in custom format for `pg_restore`, plus readable `schema.sql` and `data.sql` for `public`) and a `row-counts.txt`. They hold real user data, so they live outside the repo and are never committed.

| Date | Folder | Taken before |
|------|--------|--------------|
| 2026-12-07 | `~/my-work/backups/dayflow/2026-12-07/` (`full.dump`, `schema.sql`, `data.sql`, `row-counts.txt`; rows added later that day are only in the live database) | The 2026-12-07 database clean-up |
| 2026-12-18, 18:53 IST | `~/my-work/backups/dayflow/2026-12-18/` (the same four files). Checked: `full.dump` reads to the end and the row counts of all 15 tables match the live database | Migrations 007 and 008 (new `df_` tables) |

Take one (the password stays in your shell, never in a file):

```bash
export PGHOST='<session pooler host>' PGPORT=5432 PGUSER='postgres.<project-ref>' PGDATABASE=postgres
read -s PGPASSWORD && export PGPASSWORD
pg_dump -Fc -f full.dump
pg_dump --schema=public --data-only --no-owner -f data.sql
```

Rebuild on a new database: run `001`–`006`, then load the data. `scripts/db/load_backup.py` leaves out tables and columns the schema no longer has, loads parents first in one transaction, and prints row counts to compare with `row-counts.txt`:

```bash
python3 scripts/db/load_backup.py ~/my-work/backups/dayflow/2026-12-07/data.sql > load.sql
psql -v ON_ERROR_STOP=1 -f load.sql
```
