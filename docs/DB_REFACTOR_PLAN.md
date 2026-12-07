# Database refactor — DayFlow

Phase 7 of the [web refactor plan](./web/REFACTOR_PLAN.md): make the Supabase database as simple as the app. Only the tables and columns the product uses, a foreign key and an index wherever rows point at each other, short and fast RLS, and migrations a newcomer can read top to bottom. KISS, YAGNI, no over-engineering.

[RULES.md](./RULES.md) says apps never change the database; this phase was the owner-approved exception. Every change was reviewed and approved by the owner before it ran.

## Result (2026-12-07)

The live database is on the clean baseline.

| File | Holds |
|------|-------|
| `scripts/migrations/001_core_tables.sql` | profiles, user_settings, clients, client_conversation_messages, projects, project_reference_links, notes, note_reference_links, and their indexes |
| `002_work_tables.sql` | tasks, todos, reminders, notifications, the three client activity tables, and their indexes |
| `003_triggers.sql` | `handle_updated_at` (fixed `search_path`) and its triggers; `handle_new_user` and the `auth.users` trigger, not callable through the API |
| `004_portal_functions.sql` | the client portal functions, callable only by signed-in users |
| `005_rls.sql` | RLS on every table; every policy uses `(select auth.uid())` |

The old chain (`001`–`043`) is kept in `scripts/migrations/archive/`. The live database got to the baseline through its last three files, each applied with owner approval:

- `041_apply_pending.sql`: the never-applied intent of 038 and 039 (`profiles.theme_preference` dropped, `notes.category` nullable).
- `042_indexes.sql`: 6 missing foreign-key indexes added, 7 redundant or unused indexes dropped.
- `043_reach_baseline.sql`: dropped `reminder_occurrences`, `expo_push_tokens`, `clients.portal_enabled`, `reminders.status`, `reminders.category`; renamed two stale constraints and the `user_settings` trigger; pointed `user_settings.user_id` at `profiles`; closed the portal functions to `anon`; rewrote the policies with `(select auth.uid())`.

**Checked against live:** 15 tables, 21 indexes, 15 triggers and 31 policies, all with the same names as in `001`–`005`; row counts unchanged; Supabase security warnings went from 14 to 6 (5 are the portal functions signed-in users must call, 1 is the leaked-password dashboard setting).

**Owner decisions:** drop the unused tables and columns (their data is only in the backup); keep today's column names (`project_for`, `owner_user_id`, `eta_*`), so the web app needs no rename and desktop builds keep working; keep the three client activity tables separate; keep times as display text ("10:00 AM").

## Backup and reload

Backups live outside the repo in `~/my-work/backups/dayflow/<yyyy-mm-dd>/` ([DATABASE.md](./DATABASE.md#backups)).

```bash
export PGHOST='<session pooler host>' PGPORT=5432 PGUSER='postgres.<project-ref>' PGDATABASE=postgres
read -s PGPASSWORD && export PGPASSWORD
pg_dump -Fc -f full.dump
pg_dump --schema=public --data-only --no-owner -f data.sql
```

Rebuild on a new database: run `001`–`005` in order, then load the data with `scripts/db/load_backup.py`, which leaves out dropped tables and columns, loads parents first in one transaction, and prints row counts to compare with `row-counts.txt`:

```bash
python3 scripts/db/load_backup.py ~/my-work/backups/dayflow/2026-12-07/data.sql > load.sql
psql -v ON_ERROR_STOP=1 -f load.sql
```

## Still open (owner)

- Rehearse that rebuild once on a throwaway database (local Postgres with `auth` stand-ins, or a free Supabase project). It has not been run yet.
- Ship a new desktop release: `0.1.17` still selects `reminders.status` / `category`, so its reminders fail. The web app is already fixed.
- Turn on leaked-password protection (Supabase → Auth → Passwords).
- Reset the database password (part of it appeared in a terminal error during the backup).

## Not in scope

Renaming columns, changing time storage from text to `time`, merging the activity tables, merging owner and client policies, or anything the [PRD](./PRD.md) doesn't need.
