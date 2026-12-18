# Memory — DayFlow (web)

Short facts and decisions for web and desktop that the code does not show by itself. Shared ones: [docs/MEMORY.md](../MEMORY.md). Work left: [TASKS.md](./TASKS.md). Older history is in git.

## Status

- The live site still runs the version before Express, which talks to Supabase directly (`main`, commit `f03852c`). The Express version is on `feat/express-backend` and goes live once the server has a host.
- The newest desktop release on GitHub is `0.1.18`. It uses the old tables, so it needs a new build.

## Code decisions

- **Simplicity (owner decision, 2026-12-18).** The code follows the owner's Cafe Portal: KISS and YAGNI first, repetition is fine. Each page or dialog owns its queries and mutations. Every form has one way to save, with its checks inside `mutationFn`.
- **Complex on purpose**, because the simple version cannot do the job: the unsaved-changes guard (in-app links, tab close, desktop window close), entrance motion, page shutters, the note editor, and the assistant's tool loop.
- **Plain JavaScript** in client and server (owner decision, 2026-12-18). There is no type check, so lint, the build and a browser check have to catch mistakes.
- **Login goes through Express.** The client has no Supabase package or key. Express calls Supabase's login service with `fetch`, because its library keeps one session per process, which a server must not share between users. Tokens stay in `localStorage` instead of cookies, so the desktop app and a server on another domain work too.
- **Access is written in each query.** The server's database login skips RLS. Running queries through RLS instead would cost three more round trips per request.
- **Video goes from browser to browser** (2026-12-19), without a video service. A meeting has exactly two people, so one direct connection is enough. More people would need a service such as LiveKit.
- **The assistant runs in Express** (2026-12-18). It was a Supabase Edge Function. One backend, one language, one place for secrets.
- **Every page visit loads again and shows its skeleton,** never data from an earlier visit (owner decision). `app/router.jsx` drops page queries when the path changes. Queries of the app shell stay, with `meta: { keepOnNavigate: true }`.
- **Dialogs are rendered only while open,** inside `AnimatePresence`, so they still fade out (owner wants it kept).

## Product decisions

- Reminder alerts run in the browser (`hooks/reminders/useReminderAlerts.js`) while a workspace tab is open. There is no server job.
- Four settings are saved but nothing reads them: in-app reminders, email updates, desktop notifications, weekly digest.
- Activities are tasks, meetings and a chat per project (owner decision, 2026-12-19). Calls are gone from the web app; their rows stay in `df_activity_calls`.
- "Private notes" on a client's page (called "Conversation" before) are only for the freelancer. The chat with the client is in Activities.
- Every open meeting has a Join button, also one in an office, so someone can always join from elsewhere.
- Video is HD (720p) and keeps its sharpness: a slow connection gets fewer frames. By default Chrome shrank the picture to 640 pixels even on a fast one.
- The completion chart uses `updated_at` of a task, because there is no completed-at column.
- Projects have only active and inactive. New notes start in the category `general`.
- Incomplete forms show a toast. The button is never disabled without saying why.
- Theme choice is stored in the browser (`DF-theme`), not in the database.
- The public site has no invented people, reviews or user counts.
- Project chips show the project's initials in its colour on a card surface (owner preferred this to a solid fill).

## Traps

- `serde_json` must stay in `src-tauri/Cargo.toml`. The desktop id `com.dayflow.app` is kept for releases.
- Tailwind 4 bundles the `@import`s in `index.css`, so `@utility` rules in `src/styles/` work.
- Notes: `markedOptions.breaks` keeps the single line breaks of older plain notes. Underline is off, because Markdown has none. An upload that ends after a tab switch still lands in the text.
- `ThemeEffects` swaps only the `.ico` favicon. The PNG icons follow the device through `prefers-color-scheme` links.
- Logo icons all come from `public/logo-{light,dark}-icon.webp`. `bun run icons:generate` stops when a master in `design/brand/` and its webp differ.
