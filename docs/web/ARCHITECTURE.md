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
apps/web/client/src-tauri/   the desktop app
apps/web/server/
  index.js          starts the server, lists the routes, turns errors into messages
  routes/           addresses, one file per area
  controllers/      what each address does, with its SQL
  requireUser.js    lets only signed-in users through
  projectAccess.js  who may reach a project: its freelancer or its client
  supabase.js       the only file that calls Supabase (supabaseAuth.js for logins)
  socket.js         live chat messages (meetingRooms.js for video meetings)
  assistant/        what the assistant is told, and the call to Gemini
brand_manifest.js, shared/brand/theme.json   brand texts and design tokens
```

## From a click to the database

Example: the freelancer adds a client.

1. `ClientFormDialog` runs its `useMutation`, which calls `createClient` in `services/clients/clientsService.js`.
2. `lib/axios.js` adds the login token and sends `POST /clients`.
3. `requireUser.js` checks the token. `createClient` in `clientsController.js` checks the values and saves the row.
4. If something is wrong, such as the freelancer's own email, the answer is `{ error: "…" }` and the dialog shows it in a toast.
5. If it worked, the dialog refreshes the clients with `invalidateQueries`, shows a toast and closes.

Every page visit loads its data again and shows its skeleton, on purpose.

## Portals

| Portal | Address | Who |
|--------|---------|-----|
| Workspace | `/workspace` | Signed in |
| Client portal | `/client-portal` | Signed in, and someone's client |
| Meeting | `/meet/:id` | The freelancer and the client of that meeting |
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
| `/reminders` (only the mobile app) | `GET`, `POST`, `PUT /:id`, `DELETE /:id` |
| `/project-links`, `/note-links`, `/client-messages` | `GET`, `POST`, `PUT /:id`, `DELETE /:id` |
| `/clients` | The same, plus `GET /:id` and `PUT` / `DELETE /:id/portal-access` |
| `/notifications` | `GET` unread, `PATCH /:id` read, `GET /count` |
| `/activities` | `GET ?project_id=` or `?client_id=`, `GET /open-count` |
| `/activities/tasks`, `/activities/meetings` | `POST`, `PUT /:id`, `PATCH /:id` status, `DELETE /:id`, `GET /activities/meetings/:id` |
| `/activities/messages` | `GET ?project_id=`, `POST`, `PUT /:id`, `PUT /:id/reaction`, `DELETE /:id` |
| `/portal` | `POST /link`, `GET /projects`, `GET /activities` |
| `POST /note-images` · `POST /assistant` | Upload an image · ask Flowy (the answer is a stream) |

Errors: `400` not valid, `401` not signed in, `404` missing or not yours, `409` already exists, `429` too many requests, `500` server problem.

## Live chat

A message is saved with a normal request. Then the server sends it through Socket.IO to the freelancer and the client. `useActivityMessages` puts it in the list. After a lost connection, the list loads again.

## Video meetings

The link is `/meet/<meeting id>`. The server only introduces the two browsers to each other, then video goes directly between them (WebRTC). Strict networks need a TURN server (`TURN_…` values). Who is in a meeting is kept in memory, so run only **one** server instance.

- **Screen sharing** uses the browser's own picker (`useScreenShare`). The screen is sent in place of the camera, so the call does not connect again. Its sound is not shared. Phones can watch, not share.
- **Typing and background sounds** are taken out on the speaker's computer by the GTCRN filter (`cleanMicrophone`). If it can't start, the browser's own filter is still on.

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
- The completion chart uses a task's `updated_at`, because no column says when it was completed.
- A task or a project can be for a client. `server/isOwnClient.js` checks that the client is the user's own, else the answer is 404. The Tasks Calendar filters by client in the browser, and the client's page lists their tasks (`ClientTasksSection`).
