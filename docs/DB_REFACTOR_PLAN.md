# Database refactor plan — DayFlow

Make the Supabase database as simple as the app: only the tables and columns the product uses, clear names, a foreign key and an index wherever rows point at each other, and short, fast RLS. Same rules as the code: KISS, YAGNI, beginner-friendly, no over-engineering. Phase 7 of the [web refactor plan](./web/REFACTOR_PLAN.md).

**Status:** plan only. Nothing has been changed in the database.

**Why this is special:** [RULES.md](./RULES.md) says apps never change the database. This phase is the owner-approved exception, so every step below is SQL the owner reviews and applies (or explicitly approves being applied), one migration at a time, after a verified backup.

## Audit of the live database (2026-12-07, read-only)

Project `woitixlwfncszdmapqll` (Postgres 17). 17 tables in `public`, all small (largest: `tasks` ~820 rows, `reminder_occurrences` ~350).

**Migrations out of sync with the docs**

- `038_drop_profiles_theme_preference.sql` was never applied: `profiles.theme_preference` still exists and `handle_new_user()` still writes it.
- `039_notes_category_nullable.sql` was never applied: `notes.category` is still `NOT NULL`.
- `040_user_settings.sql` is applied.

**Unused by any app** (web reads none of these; mobile has no database yet)

- Tables: `reminder_occurrences` (Expo-era reminder history, ~350 rows) and `expo_push_tokens` (Expo push, on hold).
- Columns: `profiles.theme_preference`, `clients.portal_enabled`, `reminders.status`, `reminders.category`. `notifications.related_id` is selected but only passed through.

**Naming that confuses a newcomer**

- `projects.project_for` is a client id; elsewhere the same idea is `client_id`.
- Owner column is `user_id` everywhere except `clients.owner_user_id`.
- Same concept, different names: tasks use `due_date` / `due_time`, client activity tasks use `eta_date` / `eta_time`.
- Constraint names left over from old column names: `clients_user_id_fkey` (on `owner_user_id`), `client_conversation_messages_author_admin_id_fkey` (on `author_user_id`).
- `user_settings.user_id` points at `auth.users`; every other table points at `profiles`.
- Times are stored as display text (`"10:00 AM"`). Deliberate (web and mobile agree on it, see [MEMORY.md](./MEMORY.md)); changing it is a bigger product decision, not part of this plan.

**Indexes**

- 7 foreign keys without an index: `client_conversation_messages` (`client_id`, `author_user_id`, `author_client_id`), `note_reference_links.user_id`, `project_reference_links` (`project_id`, `user_id`), `reminder_occurrences.user_id`.
- Redundant indexes (a wider index already covers them): `notes_project_id_idx`, `projects_user_id_idx`, `tasks_user_id_idx`, `todos_user_id_idx`, `todos_user_id_status_idx`, `clients_owner_user_id_idx`. `tasks_due_date_idx` is never useful on its own (every query is per user). Supabase also reports `reminders_user_id_idx`, `clients_is_active_idx` and `todos_user_id_status_sort_order_idx` as never used.

**RLS and functions**

- 17 policies call `auth.uid()` per row; wrapping it as `(select auth.uid())` makes Postgres evaluate it once per query (Supabase advisor warning). `user_settings` already does this.
- Owner and client policies are separate permissive policies on the activity tables, `clients` and `projects` (14 advisor warnings). They work; merging them is optional.
- All six security-definer functions are callable by `anon`. `handle_new_user()` is a trigger function and should not be callable through the API at all; the portal functions only make sense for signed-in users.
- `handle_updated_at()` has no fixed `search_path`.
- Auth setting: leaked-password protection is off.

## Target: the simple schema

Same tables the app uses today, minus the dead ones:

```text
profiles ── projects ──┬── notes ── note_reference_links
   │           │       ├── project_reference_links
   │           │       └── client_activity_tasks | client_activity_meetings | client_activity_calls
   │           └─(client_id)─ clients ── client_conversation_messages
   ├── tasks, todos, reminders, notifications
   └── user_settings
```

- Every table: `id uuid` primary key (except `user_settings`, keyed by `user_id`), `created_at`, `updated_at` with the shared trigger.
- Every owner column is `user_id → profiles(id) on delete cascade`, indexed.
- Every foreign key has an index; no index exists that a wider one already covers.
- Every RLS policy uses `(select auth.uid())`.
- `CHECK` constraints stay for every status, priority and venue list (cheap, beginner-readable, no enum types).
- The three client activity tables stay separate: each has different fields, and one wide table with nullable columns would be harder to read.

## Backup first (owner, before any change)

Backups hold real user data. They live **outside the repo** and are never committed.

**Location:** `~/my-work/backups/dayflow/<yyyy-mm-dd>/` on the owner's laptop. Record the exact folder in [DATABASE.md](./DATABASE.md#backups) once taken.

1. Get the database connection string (Supabase dashboard → Connect → Session pooler). It contains the database password: keep it in your shell only, never in a file in the repo.
2. Take three dumps with the Supabase CLI:

   ```bash
   mkdir -p ~/my-work/backups/dayflow/$(date +%F) && cd ~/my-work/backups/dayflow/$(date +%F)
   ```

   ```bash
   supabase db dump --db-url "$DB_URL" -f roles.sql --role-only
   ```

   ```bash
   supabase db dump --db-url "$DB_URL" -f schema.sql
   ```

   ```bash
   supabase db dump --db-url "$DB_URL" -f data.sql --data-only --use-copy
   ```

3. Check it: the files are non-empty, `schema.sql` lists all 17 tables, and `data.sql` has a `COPY` block for `tasks`. Write the row count of each table into a `row-counts.txt` next to the dumps (one query in the SQL editor).
4. Also note the time, so any later Supabase point-in-time restore (if the plan includes it) can target just before the change.

**Revert:** restore into a fresh Supabase project (or the same one after dropping the changed objects) with `psql "$DB_URL" -f roles.sql`, then `schema.sql`, then `data.sql`, and compare against `row-counts.txt`. Rehearse this once on a throwaway project before step 2 below.

## Steps (one migration each, applied and verified before the next)

Each step is a new file in `scripts/migrations/` (append-only; never edit an old one), plus any matching change in `apps/web/src/services/db.ts` and the types, shipped together.

| # | Migration | What it does | App change | Risk |
|---|-----------|--------------|------------|------|
| 0 | — | Backup and restore rehearsal (above) | None | None |
| 1 | `041_apply_pending.sql` | Apply the intent of 038 and 039: drop `profiles.theme_preference` (after redefining `handle_new_user`) and make `notes.category` nullable | None | Low |
| 2 | `042_indexes.sql` | Add the 7 missing foreign-key indexes; drop the redundant and unused ones | None | Low |
| 3 | `043_rls_select_uid.sql` | Rewrite the 17 policies with `(select auth.uid())`; same meaning, faster | None | Low (test owner and client logins) |
| 4 | `044_function_grants.sql` | Revoke `execute` from `anon` on the security-definer functions, from everyone on `handle_new_user()`; fix `handle_updated_at` `search_path` | None | Low (test sign-up and client portal linking) |
| 5 | `045_drop_unused.sql` | Drop `reminder_occurrences`, `expo_push_tokens`, `clients.portal_enabled`, `reminders.status`, `reminders.category` | Remove them from `db.ts` and types | Medium: data is gone except in the backup. Owner confirms nothing needs them (mobile push is on hold) |
| 6 | `046_clear_names.sql` | Rename `projects.project_for → client_id`, `clients.owner_user_id → user_id`, activity `eta_date/eta_time → due_date/due_time`; rename the stale constraints; point `user_settings.user_id` at `profiles` | Update `db.ts`, types, services, RPCs and docs in the same release | **High**: installed desktop builds (`0.1.17`) and any open web tab still use the old names until updated. Ship a new desktop release with it, or skip this step |

Owner dashboard setting (no migration): turn on leaked-password protection under Auth → Passwords.

Optional, only if the owner wants it after step 6: merge each table's owner and client policies into one policy per action.

## Verify after every step

- Supabase advisors (security and performance) show fewer warnings and no new ones.
- Web: `bun run lint`, `bunx tsc -b --noEmit`, `bun run build`; sign in as the demo owner and as a real client; create, edit and delete a project, note, task, reminder and each client activity type; check the client portal shows only shared projects.
- Row counts match `row-counts.txt`, except tables a step meant to change.
- Update [DATABASE.md](./DATABASE.md), [MEMORY.md](./MEMORY.md) and the web `TASKS.md`.

## Not in this plan

Changing time storage from text to `time`, merging the activity tables, new features, or anything the [PRD](./PRD.md) doesn't need.
