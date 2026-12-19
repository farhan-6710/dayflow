![DayFlow Banner](./apps/web/client/design/brand/brand-promotion-banner-img-dark.png)

# DayFlow

**Organize your day. Elevate your flow.**

A workspace for freelancers: clients, projects, tasks, meetings, notes and reminders in one place, with a portal for their clients.

| Folder | What | Built with |
| --- | --- | --- |
| `apps/web/client` | Web app and public website | React 19, Vite, Tailwind 4, shadcn/ui, TanStack Query |
| `apps/web/client/src-tauri` | Desktop app (macOS, Windows) | Tauri 2 |
| `apps/web/server` | API for every app | Express 5, Bun, Socket.IO |
| `apps/mobile` | Android and iOS app | Flutter |
| `scripts/migrations` | The database | Supabase Postgres |

## Run it

Needs [Bun](https://bun.sh). Start the server:

```sh
cd apps/web/server
cp .env.example .env     # then fill in the values
bun install
bun run dev              # http://localhost:4000
```

Start the web app in a second terminal:

```sh
cd apps/web/client
bun install
bun run dev              # http://localhost:5173
```

The values are explained in [`server/.env.example`](./apps/web/server/.env.example) and [`client/.env.example`](./apps/web/client/.env.example). Mobile: [apps/mobile/CLAUDE.md](./apps/mobile/CLAUDE.md).

## More commands

From `apps/web/client`:

| Command | Does |
| --- | --- |
| `bun run lint` / `bun run build` | Check / build the web app |
| `bun run tauri:dev` / `tauri:build` | Run / build the desktop app |
| `bun run theme:generate` | After editing `shared/brand/theme.json` |
| `bun run brand:generate` | After editing `brand_manifest.js` |
| `bun run icons:generate` | After changing the logo |
| `bun run share-card` | Make the picture for shared links again |

From `apps/web/server`: `bun run seed:present-month-tasks` fills the demo account with tasks for this month.

## Docs

[Rules](./docs/RULES.md) · [What we build](./docs/PRD.md) · [What is left](./docs/TASKS.md) · [Database](./docs/DATABASE.md) · [Deploy](./docs/DEPLOY.md) · [Security](./docs/SECURITY.md) · Web: [how it works](./docs/web/ARCHITECTURE.md), [design](./docs/web/DESIGN.md) · Mobile: [how it works](./docs/mobile/ARCHITECTURE.md), [design](./docs/mobile/DESIGN.md)

## Live

The web app is on Vercel and updates with each push to `main`. The server will run on Render and is not live yet, see [Deploy](./docs/DEPLOY.md).

## Try DayFlow (web)

1. Open **[https://dayflow-web-version.vercel.app/](https://dayflow-web-version.vercel.app/)**
2. Sign in at **[Workspace login](https://dayflow-web-version.vercel.app/workspace/auth)** with the demo account on the login screen (or create your own)
3. Optional: clients use **[Client portal login](https://dayflow-web-version.vercel.app/client-portal/auth)** with the email their freelancer gave portal access to

The same account works on desktop and mobile.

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

## Uninstall DayFlow

**macOS:**

```bash
rm -rf /Applications/DayFlow.app
```

**Windows:**

```text
Settings → Apps → Installed apps → DayFlow → Uninstall
```
