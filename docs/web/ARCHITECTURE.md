# Architecture — DayFlow (web)

Vite SPA plus the Tauri desktop shell (`client/`), and the Express API (`server/`) that does all reads and writes for them and for the [mobile app](../mobile/ARCHITECTURE.md).

Shared product and data: [PRD](../PRD.md) · [DATABASE](../DATABASE.md) · [RULES](../RULES.md).

## System

```text
Web (Vite + React) ─┐
Desktop (Tauri) ────┼─► Express (:4000) ─► Supabase: Postgres · Auth · Storage
Mobile (Flutter) ───┘                  └► Gemini (the assistant)
Browser ◄── video and sound (WebRTC) ──► Browser, introduced by Express over Socket.IO
```

The client never talks to Supabase: Express signs people in through Supabase Auth, checks the login token on every request with Supabase's public keys, and **decides access**, because its database login skips RLS. **RLS** has the same rules for anyone who calls Supabase directly, as the current live site does. Apps do not change the schema.

## Stack

Majors from `apps/web/client/package.json`:

| Area | Choice |
|------|--------|
| Build / language | Vite 8, JavaScript (no TypeScript), ESLint 10, Bun |
| UI | React 19, React Router 7, Tailwind CSS 4 (`@tailwindcss/vite`), shadcn/ui on `radix-ui` 1, `class-variance-authority`, `tw-animate-css` |
| Fonts | `@fontsource/ovo`, `young-serif`, `merriweather` |
| Motion | framer-motion 14, `@aejkatappaja/phantom-ui` (loading skeletons), Embla carousel 8 (site) |
| Data and widgets | `@tanstack/react-query` 5, `axios` 1, recharts 3, `@dnd-kit` (core 6, sortable 10), date-fns 4, `react-day-picker` 10, sonner 2, next-themes 0.4, lucide-react |
| Note editor | Tiptap 3 (`@tiptap/react`, `starter-kit`, `extension-image`, `extensions`, `markdown`, `pm`), `@floating-ui/dom`; loaded only with the note page |
| Live | `socket.io` 4 on the server, `socket.io-client` 4; WebRTC, built into the browser |
| Server | Express 5, `pg` 8, `jose` (login tokens), `cors`, `express-rate-limit`; JavaScript run by Bun |
| Desktop | Tauri 2.11 (`@tauri-apps/api`, deep-link and opener plugins) |

Web version `0.2.0`; desktop version `0.1.17` (`src-tauri/tauri.conf.json`).

## Portals

| Portal | Base | Guards | Layout |
|--------|------|--------|--------|
| Workspace | `/workspace` | `PublicRoute` / `ProtectedRoute` | `AppLayout` |
| Client portal | `/client-portal` | `ClientPublicRoute` / `ClientProtectedRoute` | `ClientAppLayout` |
| Meeting | `/meet/:id` | `ProtectedRoute`, signs in through the client portal | none, full screen |
| Website | `/`, `/features`, `/how-it-works`, `/about`, `/contact` | none | `SiteLayout` |

Both app layouts share `AppShellLayout` (header, sidebar, main). Routes: `src/app/router.jsx` composes one tree per portal from `src/app/routes/`.

## Folders

```text
apps/web/server/
  index.js       app, CORS, route list, error messages
  verifyLogin.js     checks a login token; requireUser.js uses it for every request
  socket.js          the live connection (Socket.IO); meetingRooms.js connects the two people of a meeting
  supabase.js        the only file that calls Supabase; supabaseAuth.js holds the login helpers
  db.js          the Postgres pool
  projectAccess.js   who may reach a project: its freelancer or its client
  rateLimits.js      limits for the login routes and the assistant
  assistant/         what the model is told (instructions, tools) and the call to Gemini
  routes/            addresses only, one file per area: auth, tasks, clients, portal, …
  controllers/       the functions behind them, one file per area
  scripts/           demo task seed
apps/web/client/src/
  app/          App, router, routes/ (one tree per portal)
  pages/        one file per route: workspace/, client/, site/, auth/
  components/   one folder per area (dashboard/, tasks/, projects/, notes/, clients/,
                client-activities/, …), plus shared/, layout/, site/ and ui/ (shadcn)
  hooks/        only hooks with a real reason, by area
  services/     one axios function per endpoint, all the same shape, by area
  constants/ utils/   by area, same names
  providers/    auth, theme, unsaved changes
  lib/          session (who is signed in), axios setup (login token, error messages), queryClient, cn, entrance motion
  styles/       CSS imported by index.css: theme transition, assistant, site
apps/web/client/src-tauri/    desktop shell
brand_manifest.js     brand copy (repo root, single source)
shared/brand/          theme.json + generated theme.css (repo root)
```

## Data flow

1. **Reads:** a page calls `useQuery` with a key from `constants/shared/queryKeys.js` and a function from `services/`. Components on one page that use the same key share one request. Opening a page always fetches again, with its skeleton (`app/router.jsx`).
2. **Writes:** the component that changes data has its own `useMutation`, then invalidates the short key (such as `QUERY_KEYS.PROJECTS`), which refreshes every list and page showing it. Drag-and-drop and ticking a todo show the change at once, then reload.
3. **API calls:** every service function follows one pattern, `axios({ url: API_URL.X.url, method: API_URL.X.type, data })` and `return res.data`, with the entries in `constants/API.js`. `lib/axios.js` adds the login token, renews it shortly before it runs out, and turns a failed request into an error with the server's message.
4. **Note images and the assistant** go through the API too. The server saves an image in Supabase Storage with the user's own token, and sends the assistant's answer piece by piece. The assistant's tools run in the browser through the same services.

## Chat and video meetings

`lib/socket.js` is the one live connection. It is open only while a chat or a meeting is on screen, and shows a valid login token each time it connects.

**Chat**, one per project:
1. A message is saved with a normal `POST /activities/messages`.
2. The server sends it as `activity-message` to the freelancer and the client of that project, in all their tabs. It looks up who they are for every message, so someone who lost access hears nothing more.
3. Edits and reactions send the changed message the same way, deletes send `activity-message-deleted`. Each side has one reaction per message and changes only its own messages.
4. `useActivityMessages` adds, replaces or removes it in the loaded list. After a lost connection it loads the list again, so nothing is missed.

**Meetings:** the link is `/meet/<meeting id>`, so every meeting has one from the start and nothing extra is stored.
1. `MeetingPage` loads the meeting. The server answers only its freelancer and its client.
2. Camera check, then `meeting:join`. The server tells the person who is already there (`meeting:peer-joined`), and that person's browser makes the call.
3. The two browsers exchange `meeting:signal` messages through the server, then video and sound go directly between them.
4. `meeting:media` says whose microphone or camera is off, `meeting:peer-left` that someone left. Joining in a second tab takes over from the first (`meeting:replaced`). After a lost connection the browser joins again by itself.

The direct line needs a STUN server (Google's public one). Very strict networks also need a TURN server, set with `TURN_URL`, `TURN_USERNAME` and `TURN_CREDENTIAL`. Who is in a meeting is kept in the server's memory, so it must run as **one instance**, on a host that allows WebSockets.

## Login

1. `LoginForm` sends the email and password to `POST /auth/login`. The answer is a session: two tokens, their lifetime and the user. `lib/session.js` keeps it in `localStorage` (`DF-session`).
2. `AuthProvider` follows that saved session, in this tab and in others: it opens the app when there is one and closes it when there is none.
3. Links in emails (confirm, reset, change email) and Google come back with a `code` in the address. `utils/auth/finishAuthLink.js` trades it at `/auth/exchange`, together with a secret the server gave this browser earlier. A link therefore signs in only in the browser that asked for it.
4. When the server refuses a token or its renewal, the session is removed and the sign-in page opens.

## API (`apps/web/server`)

Every route needs `Authorization: Bearer <login token>`, except the first `/auth` row.

| Path | Methods | Notes |
|------|---------|-------|
| `/auth/login`, `/signup`, `/google`, `/exchange`, `/refresh`, `/password-reset` | POST | Open to everyone. `/google` answers with the address to open |
| `/auth/user`, `/logout`, `/password`, `/email` | GET; POST; PUT; PUT | The signed-in user's own login |
| `/note-images` | POST | The body is the image itself, up to 5 MB |
| `/assistant` | POST | Answers with a stream of JSON lines |
| `/profile`, `/profile/settings` | GET, PUT | The user's own |
| `/tasks`, `/todos`, `/projects`, `/notes` | GET, POST; `/:id` PUT, DELETE; `/order` PUT `{ ids }` | `/projects?client_id=`, `/notes?project_id=`. New rows go first. `PATCH /todos/:id { status }`, `PATCH /projects/:id { is_active }`, `GET /projects/:id` and `/notes/:id` (null when missing) |
| `/reminders` | GET, POST; `/:id` PUT, DELETE | |
| `/notifications` | GET (unread), POST; `/:id` PATCH (read) | `/count`, `/reminder-sent?reminder_id=&from=&to=` |
| `/clients` | GET, POST; `/:id` GET, PUT, DELETE | `/:id/portal-access` PUT `{ email }`, DELETE |
| `/client-messages` | GET `?client_id=`, POST; `/:id` PUT, DELETE | |
| `/project-links`, `/note-links` | GET `?project_id=` or `?note_id=`, POST; `/:id` PUT, DELETE | |
| `/activities` | GET `?project_id=` or `?client_id=` | `{ tasks, meetings }`; `/open-count` |
| `/activities/tasks`, `/activities/meetings` | POST; `/:id` PUT, PATCH `{ status }`, DELETE | Freelancer on own projects, client on what they raised. `GET /activities/meetings/:id` is for the video call |
| `/activities/messages` | GET `?project_id=`, POST `{ project_id, raised_by, body }`; `/:id` PUT `{ body }`, DELETE; `/:id/reaction` PUT `{ raised_by, reaction }` | The chat, at most 4,000 characters a message. A `reaction` of null takes it back |
| `/portal` | POST `/link`; GET `/projects`, `/activities` | For the client portal |

Errors: `400` not valid, `401` not signed in, `404` missing or not yours, `409` duplicate client email, `429` too many requests, `500` with a general message (details only in the server log).

`components/client-activities/` is shared by both portals (`raisedBy` prop).

## State

Server data lives in TanStack Query (`lib/queryClient.js`), cleared when the signed-in person changes, so its keys hold no user id. Cross-cutting state lives in `providers/`: theme (`next-themes`, key `DF-theme`), auth session, unsaved-changes guard. User settings are a query (`useUserSettings`) with a copy in `localStorage`. The assistant chat is kept in `sessionStorage` per user.

## Config

| Item | Where |
|------|-------|
| Env | `apps/web/client/.env`: optional `VITE_API_URL` (default `http://localhost:4000`) and `VITE_APP_ORIGIN` (desktop OAuth bridge). Server, `apps/web/server/.env`: `DATABASE_URL`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GEMINI_API_KEY` (only for the assistant), optional `TURN_…` (video calls), `PORT`, `CLIENT_ORIGIN` (several split by commas). Demo seed: optional `SEED_YEAR`, `SEED_MONTH`. |
| Seeds | `bun run seed:present-month-tasks` in `apps/web/server` — demo-account tasks for the current month (or `SEED_YEAR` / `SEED_MONTH`), ~85–90% done, rest missed / in progress. Helpers in `scripts/seed-tasks/`. |
| Assistant | `apps/web/server/assistant/`; model fixed to the free `gemini-3.5-flash-lite` |
| Hosting | https://dayflow-web-version.vercel.app · Desktop: https://github.com/farhan-6710/dayflow/releases |
| Demo account | Shared public account; credentials live in `src/constants/auth/demoAccount.js` and show on the login screen |
| Brand | `src/constants/brand/brandManifest.js` imports `brand_manifest.js` from the repo root; `vite.config.js` fills every `%BRAND_*%` placeholder in `index.html` (title, meta, Open Graph, icons, JSON-LD) |
| SEO / sharing | See the table below |

### SEO and sharing

Static `index.html` only (WhatsApp and most crawlers do not run JS). Copy and URLs come from `brand_manifest.js` (`siteUrl`, `seo.*`, `logo.*`). `siteUrl` is the Vercel URL above (also the desktop OAuth bridge origin when `VITE_APP_ORIGIN` is unset, via `BRAND_SITE_URL`); change it when a custom domain goes live, and update the same URL in `public/robots.txt` and `public/sitemap.xml`.

| Piece | Where |
|-------|-------|
| Title, description, canonical, theme-color | `index.html`, filled from `seo` |
| Open Graph + Twitter `summary_large_image` | `index.html`; image is an absolute URL built from `siteUrl` + `seo.image.url` |
| JSON-LD (`WebApplication`) | built in `vite.config.js`, injected at `%BRAND_JSON_LD%` |
| Share card | `public/share-card.jpg`, 1200×630, from `scripts/share-card/card.html` |
| Icons | `public/favicon-{light,dark}.png` (media-query links), `apple-touch-icon.png`, `favicon*.ico` |
| Crawlers | `public/robots.txt` (private areas disallowed), `public/sitemap.xml` (public site pages) |

Regenerate the share card: `bun run share-card` (needs Google Chrome and Pillow; fonts come from `node_modules`). Regenerate every logo icon (favicons, apple-touch, desktop, mobile): `bun run icons:generate` (needs Pillow).

### Auth redirect paths

On the Supabase Auth allow list. `<origin>` is the live site, or `http://localhost:5173` in dev.

| Path / URL | Purpose |
|------------|---------|
| `<origin>/auth/oauth-callback` | Google OAuth popup (`?next=`) |
| `<origin>/auth/desktop-oauth-bridge` | Browser → desktop handoff |
| `dayflow://auth/callback` | Desktop deep link |
| `<origin>/workspace/auth?form-type=reset-password` | Password reset |
| `<origin>/workspace/dashboard` | Default after sign-in |

Google is the only OAuth provider.

### Deploy (web)

Push to the connected git branch; Vercel builds every pushed branch as a preview; `main` is the live site. Live site: https://dayflow-web-version.vercel.app/

- Project root directory: `apps/web` (`vercel.json` builds `client/` with Bun and sets the output and the SPA rewrite).
- **The server is not hosted yet.** It needs a host, its `.env` values there, `CLIENT_ORIGIN` with the live address (and `tauri://localhost` for desktop), `VITE_API_URL` on Vercel, and the API address in the desktop CSP (`tauri.conf.json`), with both `https://` and `wss://`. One instance, with WebSockets allowed.
- Env on Vercel: `VITE_API_URL`, `VITE_APP_ORIGIN` (`https://dayflow-web-version.vercel.app`).
- Add that origin’s auth redirect paths to the Supabase allow list. Keep the desktop bridge page live for released desktop builds.

### Desktop (Tauri)

Needs Rust and Xcode CLT. From `apps/web/client`:

```bash
bun run tauri:dev
bun run tauri:build
```

Output: `src-tauri/target/release/bundle/`. Config: `src-tauri/tauri.conf.json`. Install notes: [README](../../README.md).

## Assistant (Flowy)

The round button (⌘J) opens `components/assistant/`; `hooks/assistant/useAssistant.js` runs the chat.

1. The browser sends the chat to `POST /assistant`.
2. The server adds the instructions and the list of tools, asks Gemini, and sends the answer on as JSON lines: `text` pieces, then `done`, or `error`.
3. When the model asks for a tool, such as `get_tasks`, the browser runs it through the normal API (`utils/assistant/`) and sends the result back. At most 6 rounds per question.

The chat is kept in `sessionStorage` per user. The name comes from `assistant.name` in `brand_manifest.js`, and the server repeats it in `assistant/instructions.js`. Tool names must match in `server/assistant/tools.js` and `client/src/utils/assistant/assistantTools.js`.
