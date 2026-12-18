# Database — DayFlow

One Supabase project for web, desktop and mobile. **Apps never change the database.** They only read and write existing tables. Schema changes happen only when the owner asks, as a numbered migration applied through the Supabase MCP connector ([Applying migrations](#applying-migrations)). See [RULES.md](./RULES.md).

## Model

```text
df_profiles (one row per login, with the settings)
  ├── df_projects (user_id, project_for, is_active)
  │     ├── df_notes → df_note_links
  │     ├── df_project_links
  │     └── df_activity_tasks | df_activity_meetings | df_activity_messages  (raised_by)
  ├── df_clients (owner_user_id, auth_user_id, email, portal_enabled)
  │     └── df_client_messages
  ├── df_tasks, df_todos
  ├── df_reminders
  └── df_notifications
```

`df_activity_messages` is the chat of a project (migration `009`). Only Express reads and writes it: RLS is on without policies, so mobile needs policies before it can have a chat. `df_activity_calls` is no longer used by the web app, but mobile and the current live site still read it.

The tables named `old_…` are the database before 2026-12-18. The app cannot reach them. They stay until the owner asks to drop them.

| Field | Meaning |
|-------|---------|
| `project_for` | `null` = personal; client UUID = client project |
| `is_active` | Active / inactive (no archive) |
| `raised_by` | `workspace` or `client` |
| `owner_user_id` | The freelancer a client belongs to |
| `portal_enabled` | The "Portal access" switch on the client's page |
| `auth_user_id` | The client's own login, set on their first visit |

Web and desktop read and write through `apps/web/server/controllers/`. Mobile uses Supabase directly, with its names in `apps/mobile/lib/services/db.dart`.

## Client portal

A client gets access when their freelancer turns on `portal_enabled` and they visit with the same confirmed email. After that only `auth_user_id` and the switch count.

- Express does this for the web app in `controllers/portalController.js` and `projectAccess.js`.
- The database has the same rules for direct access: `link_client_portal_user()` (true or false), `fetch_client_portal_projects()` and RLS. When one side changes, change the other.
- A trigger on `df_clients` ignores `auth_user_id` from direct access, and clears it and the switch when the email changes.

Clients read activities on shared projects and write only with `raised_by = 'client'`. Never grant `SELECT` on `auth.users`.

## Contract (do not change from app work)

**Storage:** bucket `note-images` (images inside notes; links are stored in `notes.body` as Markdown)

**Tables:** `df_profiles`, `df_clients`, `df_client_messages`, `df_projects`, `df_project_links`, `df_notes`, `df_note_links`, `df_tasks`, `df_todos`, `df_reminders`, `df_notifications`, `df_activity_tasks`, `df_activity_meetings`, `df_activity_calls`, `df_activity_messages`

**Functions / triggers:** `link_client_portal_user`, `fetch_client_portal_projects`, `protect_client_login`, `handle_new_user`, `handle_updated_at`

**Migrations:** `scripts/migrations/001`–`009` are the whole schema; a new database runs them in order. `007` put the old tables aside as `old_…`, `008` created the `df_` tables. The data was copied on 2026-12-18 and all 14 tables matched; that script is in git history (`git show d6d94f7:scripts/db/copy_old_data.sql`). `006` adds the public `note-images` Storage bucket (5 MB, PNG/JPEG/GIF/WebP; signed-in users upload to and delete from only their own `<user id>/` folder); the owner had it applied on 2026-12-08. `009` adds the chat table `df_activity_messages`. New migrations continue from `010`, append-only; never edit an applied file. The older 001–043 chain is in git history.

## Applying migrations

Schema changes happen only when the owner asks for them. Agents apply them through the **Supabase MCP connector**; there is no Drizzle, Prisma or Supabase CLI migration setup in this repo.

1. Write the SQL as the next numbered file in `scripts/migrations/` (`010_<what_it_does>.sql`, then `011`, …). Keep it minimal and additive; never edit an applied file.
2. Before anything destructive (dropping or rewriting columns, tables or data), the owner takes a backup (see below).
3. Inspect first with `execute_sql` (read-only queries) so names and current state are known.
4. Apply with the connector's `apply_migration` on project `woitixlwfncszdmapqll` (DayFlow; the other project in the account is unrelated). Use the file name without `.sql` as the migration name and the file's SQL as the query.
5. Verify with `execute_sql` that the change is live (tables, columns, policies, buckets) and report what you checked.
6. The connector sometimes times out. A timeout does not mean nothing happened: check with `execute_sql` before retrying, and retry only if the change is not there.
7. Update this file (contract, storage, migration list) and the app's MEMORY when a migration lands.

Applied through the connector so far: `006_note_images` (2026-12-08), `007_rename_old_tables` and `008_new_tables` (2026-12-18). Not applied yet: `009_activity_messages`.

## Backups

Taken by the owner before any schema change with `pg_dump` (`full.dump` in custom format for `pg_restore`, plus readable `schema.sql` and `data.sql` for `public`) and a `row-counts.txt`. They hold real user data, so they live outside the repo and are never committed.

| Date | Folder | Taken before |
|------|--------|--------------|
| 2026-12-07 | `~/my-work/backups/dayflow/2026-12-07/` (`full.dump`, `schema.sql`, `data.sql`, `row-counts.txt`; rows added later that day are only in the live database) | The 2026-12-07 database clean-up |
| 2026-12-18, 18:53 IST | `~/my-work/backups/dayflow/2026-12-18/` (the same four files). Checked: `full.dump` reads to the end and the row counts of all 15 tables match the live database | Migrations 007 and 008 (new `df_` tables) |
| 2026-12-19, 02:34 IST | `~/my-work/backups/dayflow/2026-12-19-demo-account/` (`demo-account.json`, `note-images/`). Only the demo account's `df_` rows and its one image, not a full backup. Checked: row counts and ids match the live database | Deleting the demo account and signing up again. Restored into the new login the same day; every row matches |

Take one (the password stays in your shell, never in a file):

```bash
export PGHOST='<session pooler host>' PGPORT=5432 PGUSER='postgres.<project-ref>' PGDATABASE=postgres
read -s PGPASSWORD && export PGPASSWORD
pg_dump -Fc -f full.dump
pg_dump --schema=public --data-only --no-owner -f data.sql
```

Rebuild from a backup taken **before** 2026-12-18 19:00: run `001`–`006`, load the data as below, then run `007`, `008` and the copy script from git history. `load_backup.py` does not know the `df_` tables; restore later backups from `full.dump` with `pg_restore`.

Loading an old backup: `scripts/db/load_backup.py` leaves out tables and columns the schema no longer has, loads parents first in one transaction, and prints row counts to compare with `row-counts.txt`:

```bash
python3 scripts/db/load_backup.py ~/my-work/backups/dayflow/2026-12-07/data.sql > load.sql
psql -v ON_ERROR_STOP=1 -f load.sql
```
