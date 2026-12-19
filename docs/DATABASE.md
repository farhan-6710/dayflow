# Database

One Supabase Postgres database for every app. Only the Express server reads and writes it.

## Tables

```text
df_profiles            one row per user, with their settings
├── df_clients         the freelancer's clients
│   └── df_client_messages     private notes about a client
├── df_projects        personal, or for a client
│   ├── df_project_links
│   ├── df_notes
│   │   └── df_note_links
│   ├── df_activity_tasks      tasks with the client
│   ├── df_activity_meetings   video meetings
│   └── df_activity_messages   the chat
├── df_tasks           the tasks calendar
├── df_todos           the dashboard list
├── df_reminders
└── df_notifications
```

| Column | Meaning |
|--------|---------|
| `user_id`, `owner_user_id` | The freelancer the row belongs to |
| `project_for` | The client's id. Empty means a personal project |
| `raised_by` | Who added an activity: `workspace` or `client` |
| `portal_enabled` | The "Portal access" switch of a client |
| `auth_user_id` | The client's own login, set on their first visit |
| `color_hex` | The project's colour. The app shows its nearest theme colour |

Times are text such as `"10:00 AM"`. Note images are in the Storage bucket `note-images`.

The live database also still has `df_activity_calls`. This version does not use it. The live site still reads it, so it goes after the [go-live](./TASKS.md#go-live).

## Files

A new database runs these in order:

| File | Holds |
|------|-------|
| `001_tables.sql` | Tables and indexes |
| `002_functions.sql` | Triggers (profile for a new user, `updated_at`, portal login) and portal functions |
| `003_access_rules.sql` | Row level security, for anyone who calls Supabase directly |
| `004_note_images.sql` | The image bucket |

## Change the database

Only when the owner asks.

1. Write the next file, `005_<what_it_does>.sql`. Never edit a file that has run.
2. Look at the current state first, then run it with the Supabase connector (`apply_migration`, project `woitixlwfncszdmapqll`).
3. Check that the change is there. After a timeout, check before trying again.
4. Update this page.
