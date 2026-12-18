# Naming plan

**Status: waiting for the owner's approval. Nothing in this file has been renamed yet.** Written 2026-12-18. Delete this file once the approved parts are done and the rules below have moved to [web RULES](./web/RULES.md).

The goal: read a name once and know what it is. Today the same thing often has two or three names, depending on whether you look at the screen, the address, the API or the database.

## The rules

1. **One thing, one word, everywhere.** The screen, the address, the folder, the API and the table use the same word.
2. **The word people say.** "Projects", not "Projects Management".
3. **Lists are plural nouns:** `/projects`, `getProjects`.
4. **The name says what comes back.** `/notifications/unread-count`, not `/notifications/count`.
5. **Yes/no values start with `is_` and are positive:** `is_active`, not `is_disabled`.
6. **The same idea has the same values.** Finished is always `completed`.
7. **A name is not changed when it is already clear.** The keep list is at the end.

## The four groups

They are sorted by risk, so you can approve them one by one.

| Group | What | Who notices | Risk |
|-------|------|-------------|------|
| **A** | Files, folders and functions | Nobody | Low |
| **B** | Page addresses and words on screen | Users | Low |
| **C** | API addresses | Nobody. Only our own web and mobile apps call them | Low while the server is not hosted. The mobile services change too |
| **D** | Database columns and status values | Nobody, if done in the right order | High: needs a new migration (`010` or later) and new desktop and mobile builds |

## A. Files, folders and functions

| Now | Better | Why |
|-----|--------|-----|
| `fetchTasks`, `fetchProfile`, … in `services/` | `getTasks`, `getProfile`, … | The server's controllers and Cafe Portal say `get`. The same request then has one name on both sides |
| `fetchProjectById`, `fetchClientById`, `fetchNoteById` | `getProject`, `getClient`, `getNote` | Same names as the controllers |
| `fetchProjectsByClientId` | `getClientProjects` | Shorter, and reads as a sentence |
| `fetchNotesByProjectId` | `getProjectNotes` | Same |
| `fetchActivitiesByProjectId`, `…ByClientId` | `getProjectActivities`, `getClientActivities` | Same |
| `saveUserSettings` | `updateSettings` | Every other change is called `update` |
| `linkPortalUser` | `checkPortalAccess` | It answers "is this person a client?". "Link" already means web links here |
| `pages/client/ClientProjectsPage`, `ClientDashboardPage`, … | `pages/client-portal/PortalProjectsPage`, `PortalDashboardPage`, … | `ClientDetailPage` (the freelancer's page about a client) and `ClientProjectsPage` (a page for the client) look like a pair, but belong to different portals |
| `buildClientProjectPath` | `buildPortalProjectPath` | Same mix-up with `buildClientPath` |
| `ProjectsManagementPage`, `ClientsManagementPage`, `RemindersManagementPage`, `TasksCalendarPage` | `ProjectsPage`, `ClientsPage`, `RemindersPage`, `TasksPage` | Rule 2 |
| Todos inside `dashboard/` folders | Their own `todos/` folders | Todos have their own API and table, like tasks |
| `components/client-activities/`, `ClientActivitiesBlock` | `components/activities/`, `ActivitiesPanel` | The API, the table and the portal already say "activities" |
| `components/reference-links/`, `ReferenceLinksSection` | `components/links/`, `LinksSection` | The API says `project-links` and `note-links` |
| `PortalUserHeaderMenu` | `AccountMenu` | It is in both portals, and opens the account menu |
| `DirectoryTable`, `ListingToolbar`, `ListingSearchInput` | `DataTable`, `TableToolbar`, `SearchInput` | "Directory" and "listing" are two words for one table |
| `DayflowImage` | `DayFlowImage` | Same spelling as `DayFlowLogo` |
| `accountService` and `profilesService` | `accountService` and `profileService` | There is one profile per person |
| Browser storage `dayflow.user-settings`, `dayflow.assistant-chat:` | `DF-user-settings`, `DF-assistant-chat:` | Same start as `DF-session` and `DF-theme`. An open assistant chat starts empty once |

## B. Page addresses and words on screen

| Address now | Better |
|-------------|--------|
| `/workspace/tasks-calendar` | `/workspace/tasks` |
| `/workspace/projects-management` | `/workspace/projects` |
| `/workspace/projects-management/:id/notes/:noteId` | `/workspace/projects/:projectId/notes/:noteId` |
| `/workspace/clients-management` | `/workspace/clients` |
| `/workspace/daily-reminders` | `/workspace/reminders` |
| `/client-portal/not-a-client` | `/client-portal/no-access` |

The workspace then matches the client portal, which already has `/client-portal/projects`. An old bookmark opens the dashboard, as every unknown address does today. The assistant's instructions (`server/assistant/instructions.js`) list these addresses and change with them.

| Word now | Better | Why |
|----------|--------|-----|
| Projects Management, Clients Management | Projects, Clients | Rule 2 |
| Tasks Calendar, Daily Reminders | Tasks, Reminders | Rule 2. A reminder can also be for one weekday, so "daily" is wrong |
| "provider", "freelancer", "workspace owner" | "freelancer" | Three words for one person |
| Client Activities (workspace), Activities (portal) | Activities | One name for one panel |
| Reference Links, "References" tab | Links | Shorter, and the same in both places |
| **Conversation**, "Write a message", "Send" | **Private notes**, "Write a note", "Save" | **The client never sees these messages.** The portal does not show them anywhere, but the words say the opposite. A freelancer could wait for a reply that cannot come |

With the last one, `ClientChat…` components become `ClientNotes…`, and `/client-messages` becomes `/client-notes`. If clients should be able to answer one day, keep "Conversation" and only add a line such as "Only you can see this". An older plan of yours had that chat in it.

## C. API addresses

| Now | Better | Why |
|-----|--------|-----|
| `POST /auth/exchange` | `POST /auth/finish-login` | "Exchange" does not say what is exchanged. It finishes a Google sign-in or an email link |
| `POST /auth/password-reset` | `POST /auth/forgot-password` | Same words as the form. `PUT /auth/password` does the actual change |
| `/profile/settings` | `/settings` | Settings have their own page |
| `GET /notifications` | `GET /notifications/unread` | It only returns unread ones |
| `GET /notifications/count` | `GET /notifications/unread-count` | Rule 4 |
| `PATCH /notifications/:id` | `PATCH /notifications/:id/read` | The address says what changes |
| `PATCH /todos/:id` | `PATCH /todos/:id/status` | Same |
| `PATCH /projects/:id` | `PATCH /projects/:id/status` | Same |
| `PATCH /activities/tasks/:id` (also `meetings`, `calls`) | `PATCH /activities/tasks/:id/status` | Same |
| `/client-messages` | `/client-notes` | Only with "Private notes" in group B |
| `POST /portal/link` | `POST /client-portal/access` | It checks the access |
| `GET /portal/projects`, `/portal/activities` | `GET /client-portal/projects`, `/client-portal/activities` | Same word as the address and the folder |
| `provider_name` in the answer | `freelancer_name` | One word for that person |

## D. Database

### Statuses

Three lists use three sets of values for the same idea:

| List | Now | Better |
|------|-----|--------|
| Tasks | `todo`, `in_progress`, `done`, `missed` | `pending`, `in_progress`, `completed`, `missed` |
| Todos | `pending`, `completed` | no change |
| Activities | `pending`, `in_progress`, `completed` | no change |
| Notifications | `unread`, `read` | no change |
| Projects, clients | `is_active` | no change |

Only tasks change. The app already shows `done` as "Completed". "To do" would show as "Pending", as it does for activities.

### Columns

| Table | Now | Better | Why |
|-------|-----|--------|-----|
| `df_projects` | `project_for` | `client_id` | It holds the client's id. Every other table says `client_id` |
| API only | `project_for_label` | `client_label` | Follows the line above. It is the company name, or "Myself" |
| `df_clients` | `owner_user_id` | `user_id` | The only table that says it differently |
| `df_clients` | `client_name` | `contact_name` | It is the contact person. The client itself is `company_name`. The form says "Contact name" |
| `df_clients` | `mobile_number` | `contact_number` | Pairs with `secondary_contact_number` |
| `df_clients` | `auth_user_id` | `portal_user_id` | The login this client uses for the portal |
| `df_activity_tasks` | `eta_date`, `eta_time` | `due_date`, `due_time` | The form says "Due date", and `df_tasks` uses these names |
| `df_activity_meetings` | `from_date`, `from_time`, `to_date`, `to_time` | `start_date`, `start_time`, `end_date`, `end_time` | `df_activity_calls` already uses `start_` |
| `df_reminders` | `is_disabled`, `disabled_until` | `is_active`, `paused_until` | Rule 5. Saved values turn around: disabled becomes not active |
| `df_notifications` | `notification_type` | `type` | The table already says notification |

On 2026-12-07 you decided to keep `project_for`, `owner_user_id` and `eta_*`, so that installed desktop apps kept working. Those apps still use the `old_` tables and need a new build anyway, so that reason is gone.

### Why D has to wait

The live website reads these tables directly, with the old names. **Renaming a column now would break the live site.** The safe moment is the day the Express version goes live:

1. Host the server and prepare the new web version.
2. Take a backup.
3. Run the new migration. It renames the columns, changes the task values, and updates the rules and functions that use them.
4. Publish the new web version right after it.
5. Release new mobile and desktop builds. Both read the same API, so their services need the new names too.

## What stays as it is

- **"Activities"** for tasks, meetings and calls with a client. I looked for a better word. "Client work" leaves out calls, "Events" leaves out tasks, and "Schedule" sounds like the calendar.
- `raised_by` with `workspace` and `client`: clear, and the access rules depend on it.
- `/workspace` and `/client-portal`, and every address on Supabase's list: `/auth/oauth-callback`, `/auth/desktop-oauth-bridge`, `dayflow://auth/callback`, `/workspace/auth?form-type=reset-password`, `/workspace/dashboard`. Installed apps and emails use them.
- `/auth/login`, `/signup`, `/google`, `/refresh`, `/logout`, `/user`, `/password`, `/email`: the usual names.
- `/tasks`, `/todos`, `/projects`, `/notes`, `/clients`, `/reminders`, `/project-links`, `/note-links`, `/note-images`, `/assistant`, and `/order` for dragging.
- `create…`, `update…`, `delete…`, `reorder…` functions, and `XFormDialog`, `DeleteXDialog`, `XFormFields` components.
- `df_` table names, `is_active`, `portal_enabled`, `color_hex`, `sort_order`.

## Not a naming problem, but found on the way

Four switches in Settings are saved, but nothing reads them: in-app reminders, email updates, desktop notifications and weekly digest. The screen promises something that does not happen. They should be built or removed, as a separate task.

## My recommendation

1. Approve **A, B and C** now, as one change. The server is not hosted yet, so the API can still change for free.
2. Approve **D** now as well, but run it on the day the Express version goes live.

## Questions for you

1. A, B and C now: yes, or only some of them?
2. D on go-live day: yes or no?
3. Should "Conversation" become "Private notes", or will clients be able to answer one day? **Done 2026-12-19 for the words on screen:** clients now have their own chat. The code names (`ClientChat…`, `/client-messages`) still wait for approval.
