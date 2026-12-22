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
│   ├── df_activity_meetings   meetings, with a Google Meet link when online
│   └── df_activity_messages   the chat
├── df_tasks           My Calendar's tasks, each on a project or personal
├── df_todos           the dashboard list
├── df_reminders
└── df_notifications
```

| Column | Meaning |
|--------|---------|
| `user_id`, `owner_user_id` | The freelancer the row belongs to |
| `project_for` | The client's id. Empty means a personal project. Every client has at least one: the server adds the first with the client and refuses to delete or move the last |
| `project_id` (tasks) | The project a task is on, which also gives its client. Empty means a personal task. Deleting the project keeps the task |
| `status` (tasks) | `todo`, `in_progress`, `done` or `overdue`, chosen by the user. A task is open until it is `done`. The Overdue counts show every open task with a due date before today, whatever its status says |
| `meet_link` | The Google Meet link of an online meeting, made by the server ([Deploy](./DEPLOY.md#google-meet-links)) |
| `raised_by` | Who added an activity: `workspace` or `client` |
| `portal_enabled` | The "Portal access" switch of a client |
| `auth_user_id` | The client's own login, set on their first visit |
| `remind_on` | The date of a reminder that rings once. Empty means it repeats on `days_of_week` |
| `color_hex` | The colour of a project or a client, chosen from `avatarColors.js`. `#2e2e2e` (charcoal) shows as the `primary` colour, so it follows light and dark mode |

Times are text such as `"10:00 AM"`. Note images are in the Storage bucket `note-images`.

The live database also still has `df_activity_calls`. Nothing uses it, so it can be dropped ([Tasks](./TASKS.md#go-live)).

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

1. Change the files above, so a new database is right from the start. Add no new file for a change.
2. Write a separate SQL script that brings the live database to the same state. It is not kept in the repository.
3. Look at the current state first. Then the owner runs the script, in the Supabase SQL editor (project `woitixlwfncszdmapqll`).
4. Check that the change is there. After a timeout, check before trying again.
5. Update this page.
