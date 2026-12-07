# Database — DayFlow

One Supabase project for web, desktop and mobile. **Apps never change the database.** They only read and write existing tables. See [RULES.md](./RULES.md).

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

Column selects: `apps/web/src/services/db.ts`. Mobile will keep its own names in Dart when it connects.

## Client portal

Clients never own `projects`. Access only through:

- `link_client_portal_user()` — link login email to a `clients` row
- `fetch_client_portal_projects()` — projects shared with the client
- `client_portal_can_access_project(uuid)` — per-project check

Clients read activities on accessible projects and write only with `raised_by = 'client'`. Never grant `SELECT` on `auth.users`.

## Contract (do not change from app work)

**Tables:** `profiles`, `projects`, `notes`, `note_reference_links`, `project_reference_links`, `clients`, `client_conversation_messages`, `tasks`, `todos`, `reminders`, `notifications`, `client_activity_tasks`, `client_activity_meetings`, `client_activity_calls`, `user_settings`

**RPCs / triggers:** `link_client_portal_user`, `fetch_client_portal_projects`, `client_portal_can_access_project`, `client_portal_session_email`, `client_portal_resolved_email`, `handle_new_user`, `handle_updated_at`

**Migrations:** `scripts/migrations/001`–`005` are the clean baseline: the whole schema, readable top to bottom. A new database runs them in order. The live database got there from the old chain, kept in `scripts/migrations/archive/` (last: `043_reach_baseline.sql`, 2026-12-07). New migrations continue from `006`, append-only; never edit an applied file. Backup loader: `scripts/db/load_backup.py`.

## Backups

Taken by the owner before any schema change with `pg_dump` (`full.dump` in custom format for `pg_restore`, plus readable `schema.sql` and `data.sql` for `public`) and a `row-counts.txt`. They hold real user data, so they live outside the repo and are never committed.

| Date | Folder | Taken before |
|------|--------|--------------|
| 2026-12-07 | `~/my-work/backups/dayflow/2026-12-07/` (`full.dump`, `schema.sql`, `data.sql`, `row-counts.txt`; rows added later that day are only in the live database) | Phase 7 of the [DB refactor plan](./DB_REFACTOR_PLAN.md) |
