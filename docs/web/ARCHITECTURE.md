# Architecture (web and server)

```text
Web (React) ─────┐
Desktop (Tauri) ─┼─► Express server (:4000) ─► Supabase: logins, Postgres, images
Mobile (Flutter) ┘                          └► Gemini: the assistant
```

## Where things are

```text
apps/web/client/src/
  app/          routes, one file per portal
  pages/        one file per page
  components/   one folder per area, plus shared/, layout/ and ui/ (shadcn)
  services/     the API calls, one function per endpoint
  constants/    API.js (addresses), query keys, options and texts
  hooks/ utils/ providers/ lib/
apps/web/client/test/        Vitest tests of the logic with edge cases
apps/web/client/src-tauri/   the desktop app
apps/web/server/
  index.js          starts the server, lists the routes, turns errors into messages
  routes/           addresses, one file per area
  controllers/      what each address does, with its SQL
  lib/              what the controllers share:
    db.js             the Postgres pool
    requireUser.js    lets only signed-in users through (verifyLogin.js checks the token)
    projectAccess.js  who may reach a project: its freelancer or its client
    clientProjects.js a client's projects: whose client it is, and keeping its last project
    supabase.js       the only file that calls Supabase (supabaseAuth.js for logins)
    socket.js         live chat messages
    googleMeet.js     gets a Google Meet link from our Apps Script (scripts/google-meet/)
    rateLimits.js, isFilled.js
  assistant/        what the assistant is told, and the call to Gemini
brand_manifest.js, shared/brand/theme.json   brand texts and design tokens
```

## From a click to the database

Example: the freelancer adds a client.

1. `ClientFormDialog` runs its `useMutation`, which calls `createClient` in `services/clients/clientsService.js`.
2. `lib/axios.js` adds the login token and sends `POST /clients`.
3. `lib/requireUser.js` checks the token. `createClient` in `clientsController.js` checks the values and saves the row.
4. If something is wrong, such as the freelancer's own email, the answer is `{ error: "…" }` and the dialog shows it in a toast.
5. If it worked, the dialog refreshes the clients with `invalidateQueries`, shows a toast and closes.

Every page visit loads its data again and shows its skeleton, on purpose.

## Portals

| Portal | Address | Who |
|--------|---------|-----|
| Workspace | `/workspace` | Signed in |
| Client portal | `/client-portal` | Signed in, and someone's client |
| Website | `/` and its pages | Everyone |

## API

Every address needs `Authorization: Bearer <token>`, except the first two rows.

| Address | What |
|---------|------|
| `GET /health` | Says that the server is awake |
| `POST /auth/login`, `/signup`, `/google`, `/exchange`, `/refresh`, `/password-reset` | Sign in and sign up. `/exchange` finishes Google and email links |
| `GET /auth/user` · `POST /auth/logout` · `PUT /auth/password`, `/auth/email` | The own login |
| `/profile`, `/profile/settings` | `GET`, `PUT` |
| `/tasks`, `/todos`, `/projects`, `/notes` | `GET`, `POST`, `PUT /:id`, `DELETE /:id`, `PUT /order`. Also `PATCH /todos/:id` and `/projects/:id` for the status, `GET /projects/:id` and `/notes/:id` |
| `GET /tasks`, `GET /notes` | All rows, or fewer: `/tasks?from=&to=&project_id=&client_id=` (from and to are due dates), `/notes?project_id=` |
| `GET /dashboard-stats` | The numbers on the dashboard's cards and the account page. `?from=&to=` counts only what was created on those days |
| `GET /task-completion` | How many tasks were completed on each day of the last 12 months, for the Task completion chart |
| `GET /weekly-insights`, `/activity-snapshot` | The numbers of the cards with these names |
| `GET /unread-notifications` | The number on the bell |
| `POST /portal-access` | Whether the user may open the client portal. The first time, it connects them to their freelancer |
| `GET /analytics-stats` | The Analytics page: tasks by the status the user chose, and the notes of each project |
| `GET /home-tasks` (only the mobile app) | Home: today's tasks, and the nearest overdue and upcoming ones with their totals |
| `GET /tasks/search`, `/notes/search` | For Flowy: the first 10 matches and how many there are |
| `/reminders` (only the mobile app) | `GET`, `POST`, `PUT /:id`, `DELETE /:id` |
| `/project-links`, `/note-links`, `/client-messages` | `GET`, `POST`, `PUT /:id`, `DELETE /:id` |
| `/clients` | The same, plus `GET /:id` and `PUT` / `DELETE /:id/portal-access` |
| `/notifications` | `GET` unread, `PATCH /:id` read |
| `/activities` | `GET ?project_id=` or `?client_id=`, or without either all of the user's own projects. With `?from=&to=` only those days (My Calendar) |
| `/activities/tasks`, `/activities/meetings` | `POST`, `PUT /:id`, `PATCH /:id` status, `DELETE /:id` |
| `/activities/messages` | `GET ?project_id=`, `POST`, `PUT /:id`, `PUT /:id/reaction`, `DELETE /:id` |
| `/portal` | `GET /projects`, `GET /activities`, `GET /tasks?project_id=` (the freelancer's tasks on shared projects, to read) |
| `POST /note-images` · `POST /assistant` | Upload an image · ask Flowy (the answer is a stream) |

Errors: `400` not valid, `401` not signed in, `404` missing or not yours, `409` already exists or not allowed now (such as a client's last project), `429` too many requests, `500` server problem, `502` no Google Meet link.

## Live chat

A message is saved with a normal request. Then the server sends it through Socket.IO to the freelancer and the client. `useActivityMessages` puts it in the list. After a lost connection, the list loads again.

## My Calendar

`/workspace/my-calendar` shows the user's tasks (`GET /tasks?from=&to=`) with the client tasks and meetings of their projects (`GET /activities?from=&to=`). `useCalendarItems` loads the six weeks around the month on screen, and the same for the selected day when it is in another month. `toCalendarItems` turns all three into one shape, so the month, week and day views and the day panel draw them the same way. A client activity takes the colour of the matching task status. Tasks open their details and can be dragged into order; a client task or meeting opens its project. Saving any of them refreshes `TASKS` or `ACTIVITIES`, so the calendar is up to date at once.

A task is personal or on a project (`project_id`). The server adds the project's name and client (`client_id`), which the calendar's client filter and the client page use.

## Google Meet

An online meeting gets a Google Meet link when it is created, or when it becomes online. The server asks our Apps Script (`lib/googleMeet.js`, [setup](../DEPLOY.md#google-meet-links)) and saves the link with the meeting only once it has one, so a failed try saves nothing and can be tried again. It can take up to a minute: the meeting forms say "Your meeting link is being prepared…" with a spinner and save only once. Join opens the link in a new tab.

## Assistant

The browser or the phone sends the chat to `POST /assistant`, and the server asks Gemini. When Gemini needs data, it names a tool. The browser runs it with the normal services (`utils/assistant/`), the phone with `features/assistant/`, and sends the result back. Tool names must match in `server/assistant/tools.js`, `assistantTools.js` and `assistant_tools.dart`.

## Login addresses

These are on the Supabase allow list. Do not change them.

- `<site>/auth/oauth-callback`
- `<site>/auth/desktop-oauth-bridge` (for desktop and mobile)
- `<site>/workspace/auth?form-type=reset-password`
- `<site>/workspace/dashboard`
- `dayflow://auth/callback`

## Good to know

- More complex on purpose: the unsaved-changes guard, page animations, the note editor and the assistant.
- `constants/brand/brandManifest.js` and `vite.config.js` fill the page title, icons and share texts from `brand_manifest.js`. When the site address changes, also edit `VITE_APP_ORIGIN`, `public/robots.txt` and `public/sitemap.xml`.
- `@floating-ui/dom` and `@tiptap/pm` are not imported by our code, but the note editor needs them. `serde_json` must stay in `Cargo.toml`.
- The web and mobile apps never load all tasks. `GET /tasks`, `/notes` and `/activities` without a filter still answer everything, because older desktop and mobile versions ask for that.
- The completion chart uses a task's `updated_at`, because no column says when it was completed.
- Every client has at least one project: `createClient` adds one with the client's name, and the server refuses (409) to delete or move a client's last project.
- `TasksSection` lists the tasks of a client, a project, or (read-only) a shared project in the client portal.
