![DayFlow Banner](./apps/web/client/design/brand/brand-promotion-banner-img-dark.png)

# DayFlow

**Organize your day. Elevate your flow.**

A workspace built for freelancers to manage clients, projects, tasks, meetings, notes, reminders, and more, all in one place. One Supabase project (logins, Postgres, image storage) serves every surface. Web and desktop go through a small Express API. Mobile talks to Supabase directly.

| Package | Role | Dev URL |
| --- | --- | --- |
| `apps/web/client` | Vite + React app: workspace, client portal, public site | `http://localhost:5173` |
| `apps/web/server` | Express API between the web app and Postgres | `http://localhost:4000` |
| `apps/web/client/src-tauri` | Tauri 2 desktop shell around the web build (macOS, Windows) | n/a |
| `apps/mobile` | Flutter app. Sign-in, reminders, tasks and todos are real; other screens use sample data | n/a |

## Stack

**Web:** Vite 8, React 19, JavaScript, React Router 7, Tailwind CSS 4, shadcn/ui (Radix), framer-motion, recharts, `@dnd-kit`, date-fns, sonner, next-themes, Embla carousel, TanStack Query, axios. Package manager: Bun.
**Desktop:** Tauri 2 (Rust), `dayflow://` deep link for Google sign-in.
**Mobile:** Flutter (Dart SDK ^3.13.7) with `supabase_flutter` and local notifications.
**Backend:** Express 5 with `pg` (JavaScript, run by Bun) for the web app. It checks logins, runs the SQL, stores note images and answers the Flowy assistant (Gemini). Supabase holds the logins, the Postgres database with RLS, and the images.

Brand copy (name, tagline, descriptions, portals) lives in [`brand_manifest.js`](./brand_manifest.js). Web imports it directly; mobile reads a generated Dart file. Theme tokens live in [`shared/brand/theme.json`](./shared/brand/theme.json).

## Layout

```
brand_manifest.js      Brand copy, single source
apps/
  web/client/           Vite app (src: pages, components, hooks, services, constants, utils)
    src-tauri/          Desktop shell
    scripts/            Theme, brand, icon and share-card generators
  web/server/           Express API: routes/ (addresses), controllers/ (what they do), assistant/, scripts/ (demo tasks)
  mobile/               Flutter app
shared/brand/           theme.json (tokens) and the generated theme.css
scripts/                migrations/ (schema 001–008) and db/ (backup loader)
docs/                   PRD, RULES, MEMORY, DATABASE + web/ and mobile/ docs
```

Web alias: `@/*` maps to `apps/web/client/src`.

## Setup

Requires Bun. Mobile needs Flutter and Xcode or Android Studio.

```sh
cd apps/web/server
cp .env.example .env     # then fill in the values
bun install
bun run dev              # http://localhost:4000
```

In a second terminal:

```sh
cd apps/web/client
bun install
bun run dev              # http://localhost:5173
```

Every value is explained in [`apps/web/server/.env.example`](./apps/web/server/.env.example) and [`apps/web/client/.env.example`](./apps/web/client/.env.example).

**Database:** the web app uses an existing Supabase project and never changes it. The whole schema is `scripts/migrations/001`–`009`; new changes are append-only files from `010`, applied through the Supabase MCP connector when the owner asks ([DATABASE](./docs/DATABASE.md#applying-migrations)). Backups and reloading: [DATABASE](./docs/DATABASE.md).

Mobile: copy `apps/mobile/env.example.json` to `env.json`, fill it in, then `flutter run --dart-define-from-file=env.json`.

## Environment variables

| Name | Where | Purpose | Where to get it |
| --- | --- | --- | --- |
| `VITE_API_URL` | `apps/web/client/.env` | Address of the Express API (default `http://localhost:4000`) | Where the server runs |
| `DATABASE_URL` | `apps/web/server/.env` | Postgres connection string. **Secret** | Supabase → Connect → Session pooler |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | `apps/web/server/.env` | Logins and note images | Supabase → Connect |
| `GEMINI_API_KEY` | `apps/web/server/.env` | The Flowy assistant. Without it, only the assistant is off. **Secret** | Google AI Studio |
| `TURN_URL`, `TURN_USERNAME`, `TURN_CREDENTIAL` | `apps/web/server/.env` | Optional TURN server, for video calls from strict networks. **Secret** | A TURN provider |
| `PORT`, `CLIENT_ORIGIN` | `apps/web/server/.env` | API port and the client addresses allowed to call it | Your choice |
| `VITE_APP_ORIGIN` | `apps/web/client/.env` | Optional origin of the desktop OAuth bridge page (defaults to `siteUrl`) | Your deployed URL |
| `SEED_YEAR`, `SEED_MONTH` | shell | Optional month for the demo seed | Your choice |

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

From `apps/web/server`: `bun run dev`, `bun run start`, and `bun run seed:present-month-tasks` (demo-account tasks for the current month).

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
| Database, logins, images | Supabase; migrations through the Supabase MCP connector |

---

## Try DayFlow (web)

1. Open **[https://dayflow-web-version.vercel.app/](https://dayflow-web-version.vercel.app/)**
2. Sign in at **[Workspace login](https://dayflow-web-version.vercel.app/workspace/auth)** with the demo account on the login screen (or create your own)
3. Optional: clients use **[Client portal login](https://dayflow-web-version.vercel.app/client-portal/auth)** with the email their freelancer gave portal access to

The same account works on desktop and mobile.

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
