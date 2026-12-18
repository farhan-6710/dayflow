![DayFlow Banner](./apps/web/client/design/brand/brand-promotion-banner-img-dark.png)

# DayFlow

**Organize your day. Elevate your flow.**

A workspace built for freelancers to manage clients, projects, tasks, meetings, notes, reminders, and more, all in one place. One Supabase project (Auth, Postgres, RLS) serves every surface. The web app reads and writes through a small Express API; mobile talks to Supabase directly.

| Package | Role | Dev URL |
| --- | --- | --- |
| `apps/web/client` | Vite + React app: workspace, client portal, public site | `http://localhost:5173` |
| `apps/web/server` | Express API between the web app and Postgres | `http://localhost:4000` |
| `apps/web/client/src-tauri` | Tauri 2 desktop shell around the web build (macOS, Windows) | n/a |
| `apps/mobile` | Flutter app, UI-only preview with sample data | n/a |
| `supabase/functions/assistant` | Edge Function for the Flowy assistant (Gemini) | n/a |

## Stack

**Web:** Vite 8, React 19, JavaScript, React Router 7, Tailwind CSS 4, shadcn/ui (Radix), framer-motion, recharts, `@dnd-kit`, date-fns, sonner, next-themes, Embla carousel. Package manager: Bun.
**Desktop:** Tauri 2 (Rust), `dayflow://` deep link for Google sign-in.
**Mobile:** Flutter (Dart SDK ^3.13.7), no packages yet.
**Backend:** Express 5 with `pg` (JavaScript, run by Bun) for the web app. Supabase Auth, Postgres with RLS, Storage and one Edge Function. Apps never change the schema.

Brand copy (name, tagline, descriptions, portals) lives in [`brand_manifest.js`](./brand_manifest.js). Web imports it directly; mobile reads a generated Dart file. Theme tokens live in [`shared/brand/theme.json`](./shared/brand/theme.json).

## Layout

```
brand_manifest.js      Brand copy, single source
apps/
  web/client/           Vite app (src: pages, components, hooks, services, constants, utils)
    src-tauri/          Desktop shell
    scripts/            Theme / brand generators, logo scripts, demo seeds
  web/server/           Express API (index.js, auth.js, one file per area in routes/)
  mobile/               Flutter app (lib/{app,core,features,shared})
shared/brand/           theme.json (tokens) and the generated theme.css
supabase/functions/     assistant Edge Function
scripts/                migrations/ (schema 001–008) and db/ (backup loader, data copy)
docs/                   PRD, RULES, MEMORY, DATABASE + web/ and mobile/ docs
```

Web alias: `@/*` maps to `apps/web/client/src`.

## Setup

Requires Bun. Mobile needs Flutter and Xcode or Android Studio.

```sh
cd apps/web/server
cp .env.example .env     # then fill in DATABASE_URL and SUPABASE_URL
bun install
bun run dev              # http://localhost:4000
```

In a second terminal:

```sh
cd apps/web/client
cp .env.example .env     # then fill in the Supabase URL and publishable key
bun install
bun run dev              # http://localhost:5173
```

Environment variable names (no values) are in [`apps/web/client/.env.example`](./apps/web/client/.env.example) and, for the assistant Edge Function, [`supabase/functions/.env.example`](./supabase/functions/.env.example).

**Database:** the web app uses an existing Supabase project and never changes it. The whole schema is `scripts/migrations/001`–`008`; new changes are append-only files from `009`, applied through the Supabase MCP connector when the owner asks ([DATABASE](./docs/DATABASE.md#applying-migrations)). Backups and reloading: [DATABASE](./docs/DATABASE.md). The assistant function is deployed with the Supabase CLI and needs `GEMINI_API_KEY` as a secret.

Mobile: `cd apps/mobile && flutter pub get && flutter run`.

## Environment variables

| Name | Where | Purpose | Where to get it |
| --- | --- | --- | --- |
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` | `apps/web/client/.env` | Supabase project (public by design) | Supabase dashboard → API |
| `VITE_API_URL` | `apps/web/client/.env` | Address of the Express API (default `http://localhost:4000`) | Where the server runs |
| `DATABASE_URL` | `apps/web/server/.env` | Postgres connection string. **Secret** | Supabase → Connect → Session pooler |
| `SUPABASE_URL` | `apps/web/server/.env` | Checks login tokens | Same as `VITE_SUPABASE_URL` |
| `PORT`, `CLIENT_ORIGIN` | `apps/web/server/.env` | API port and the client addresses allowed to call it | Your choice |
| `VITE_APP_ORIGIN` | `apps/web/client/.env` | Optional origin of the desktop OAuth bridge page (defaults to `siteUrl`) | Your deployed URL |
| `SEED_EMAIL`, `SEED_PASSWORD`, `SEED_YEAR`, `SEED_MONTH` | `apps/web/client/.env` | Demo seed scripts only (shared demo account) | Demo account |
| `GEMINI_API_KEY` | Edge Function secret | The Flowy assistant | Google AI Studio |

Mobile reads its values from `apps/mobile/env.json` (copy `env.example.json`).

## Scripts

From `apps/web/client`:

| Script | Does |
| --- | --- |
| `bun run dev` | Vite dev server on port 5173 |
| `bun run build` | Checks generated theme and brand files, then `vite build` |
| `bun run lint` | ESLint |
| `bun run theme:generate` | Rebuild `shared/brand/theme.css` from `theme.json` |
| `bun run brand:generate` | Rebuild `apps/mobile/lib/constants/brand_manifest.dart` from `brand_manifest.js` |
| `bun run icons:generate` | Rebuild favicons, desktop and mobile icons from `public/logo-{light,dark}-icon.webp` |
| `bun run share-card` | Rebuild the 1200×630 share image |
| `bun run tauri:dev` / `tauri:build` | Desktop app |
| `bun run seed:present-month-tasks` | Demo-account tasks for the current month (demo account only) |

From `apps/web/server`: `bun run dev`, `bun run start`.

From `apps/mobile`: `flutter analyze`, `flutter test`, `dart format .`.

## Docs

Start with [CLAUDE.md](./CLAUDE.md). Brand values: [brand_manifest.js](./brand_manifest.js). Shared: [PRD](./docs/PRD.md), [RULES](./docs/RULES.md), [SECURITY](./docs/SECURITY.md), [MEMORY](./docs/MEMORY.md), [DATABASE](./docs/DATABASE.md). Per package: [docs/web/](./docs/web/) (ARCHITECTURE, DESIGN, RULES, TASKS, MEMORY) and [docs/mobile/](./docs/mobile/).

## Deploy

| Surface | Where |
| --- | --- |
| Web client | Vercel, root directory `apps/web` (`vercel.json` builds `client/`), redeploys on push to `main`: https://dayflow-web-version.vercel.app |
| Web server | **Not hosted yet.** The client needs its address in `VITE_API_URL` before this version can go live |
| Desktop | [GitHub Releases](https://github.com/farhan-6710/dayflow/releases) (`.dmg`, `.exe`), built by hand with `tauri:build` |
| Mobile | Not released |
| Database, Edge Function | Supabase; migrations through the Supabase MCP connector, function deployed by the owner |

---

## Try DayFlow (web)

1. Open **[https://dayflow-web-version.vercel.app/](https://dayflow-web-version.vercel.app/)**
2. Sign in at **[Workspace login](https://dayflow-web-version.vercel.app/workspace/auth)** with the demo account on the login screen (or create your own)
3. Optional: clients use **[Client portal login](https://dayflow-web-version.vercel.app/client-portal/auth)** with the email their freelancer gave portal access to

The same account works on desktop; the mobile preview does not sign in yet.

---

## Install desktop

1. Open **[GitHub Releases](https://github.com/farhan-6710/dayflow/releases)** and go to the latest release.
2. Under **Assets**, download the file for your computer:
   - **macOS:** the link ending in `.dmg`
   - **Windows:** the link ending in `.exe`
3. **macOS:** open the `.dmg`, drag **DayFlow** into **Applications**, then eject the disk image (`hdiutil eject /Volumes/DayFlow`).
4. **Windows:** run the `.exe` installer.

### If your system blocks the app

**macOS** — if you see *“DayFlow” is damaged and can’t be opened. You should move it to the Bin*:

```bash
xattr -cr /Applications/DayFlow.app
```

Then open DayFlow again from Applications (or right-click → Open).

**Windows** — if Windows blocks the installation:

```text
More info → Run anyway
```

Google sign-in on desktop opens the system browser and returns via `dayflow://`.

---

## Uninstall DayFlow

**macOS:**

```bash
rm -rf /Applications/DayFlow.app
```

**Windows:**

```text
Settings → Apps → Installed apps → DayFlow → Uninstall
```
