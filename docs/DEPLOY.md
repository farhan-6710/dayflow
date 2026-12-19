# Deploy

Where DayFlow runs, and how to set it up. What is still open: [Tasks](./TASKS.md#go-live).

| Part | Runs on |
|------|---------|
| Web app (`apps/web/client`) | Vercel |
| API (`apps/web/server`) | Render, free plan |
| Database, logins, note images | Supabase |
| Pinger | UptimeRobot calls the API's `/health` every 5 minutes |

- There is one environment: production. Vercel and Render deploy each push to `main`.
- Local work uses the same database, so changes made while testing are real.
- A free Render server goes to sleep after 15 minutes without requests, and waking it takes about a minute. The pinger keeps it awake.
- Render gives 750 free hours a month to all free services together. This server uses about 744, so do not add a second free one.

## Render

One Web Service:

| Setting | Value |
|---------|-------|
| Name | `dayflow-api` |
| Branch | `main` |
| Root Directory | `apps/web/server` |
| Build Command | `bun install --frozen-lockfile` |
| Start Command | `bun run start` |
| Health Check Path | `/health` |
| Region | Singapore, the nearest to Supabase in Seoul. It cannot be changed later |
| Instances | 1. Meetings are kept in memory |

| Value | |
|-------|---|
| `DATABASE_URL`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GEMINI_API_KEY` | The same as in `apps/web/server/.env` |
| `CLIENT_ORIGIN` | `https://dayflow-web-version.vercel.app,tauri://localhost,http://tauri.localhost` (the website, and the desktop app on macOS and Windows) |
| `BUN_VERSION` | The version used locally (`bun --version`) |
| `TURN_…` | Optional, see `.env.example` |

Do not set `PORT`. Render does that.

## Vercel

Root Directory is `apps/web`. `vercel.json` there holds the rest.

| Value | |
|-------|---|
| `VITE_API_URL` | The address of `dayflow-api`, without `/` at the end |
| `VITE_APP_ORIGIN` | `https://dayflow-web-version.vercel.app` |

Vite puts them in during the build, so deploy again after changing one.

## Desktop app

Set the new version in `src-tauri/tauri.conf.json` and `src-tauri/Cargo.toml`. Then, from `apps/web/client`, on the system you build for:

```bash
VITE_API_URL=https://dayflow-api-eo4x.onrender.com bun run tauri:build
```

Without `VITE_API_URL` the app looks for the server on the user's own computer. When the server's address changes, also change it in the `csp` in `tauri.conf.json`.

## UptimeRobot

One HTTP monitor: `https://<address of dayflow-api>/health`, every 5 minutes.
