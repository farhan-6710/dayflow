# Deploy

Where DayFlow runs, and how to set it up. What is still open: [Tasks](./TASKS.md#go-live).

| Part | Runs on |
|------|---------|
| Web app (`apps/web/client`) | Vercel |
| API (`apps/web/server`) | Render, free plan |
| Database, logins, note images | Supabase |
| Google Meet links | A Google Apps Script, in the owner's Google account |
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
| Instances | 1. Live chat connections are kept in memory |

| Value | |
|-------|---|
| `DATABASE_URL`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GEMINI_API_KEY` | The same as in `apps/web/server/.env` |
| `CLIENT_ORIGIN` | `https://dayflow-web-version.vercel.app,tauri://localhost,http://tauri.localhost` (the website, and the desktop app on macOS and Windows) |
| `BUN_VERSION` | The version used locally (`bun --version`) |
| `MEET_SCRIPT_URL`, `MEET_SCRIPT_SECRET` | The Google Meet script, see [below](#google-meet-links) |

Do not set `PORT`. Render does that.

## Vercel

Root Directory is `apps/web`. `vercel.json` there holds the rest.

| Value | |
|-------|---|
| `VITE_API_URL` | The address of `dayflow-api`, without `/` at the end |
| `VITE_APP_ORIGIN` | `https://dayflow-web-version.vercel.app` |

Vite puts them in during the build, so deploy again after changing one.

## Desktop app

First set the new version in `src-tauri/tauri.conf.json`, `src-tauri/Cargo.toml` and `src-tauri/Cargo.lock` (the package `app`). Then, from `apps/web/client`, on the system you build for:

```bash
VITE_API_URL=https://dayflow-api-eo4x.onrender.com bun run tauri:build
```

Without `VITE_API_URL` the app looks for the server on the user's own computer. When the server's address changes, also change it in the `csp` in `tauri.conf.json`.

## UptimeRobot

One HTTP monitor: `https://<address of dayflow-api>/health`, every 5 minutes.

## Google Meet links

An online meeting gets its Meet link from `scripts/google-meet/Code.gs`. The script adds the meeting to its owner's Google Calendar with a Meet and answers the link. It runs as the owner, so every meeting shows in that calendar.

1. Open [script.google.com](https://script.google.com) with the Google account that should own the meetings, and choose **New project**.
2. Name it **DayFlow Meet Links**. Under Project Settings, set the time zone to the one the app's meeting times are in (India: `Asia/Kolkata`), and tick **Show "appsscript.json" manifest file in editor**.
3. Paste `scripts/google-meet/Code.gs` into `Code.gs`, and `scripts/google-meet/appsscript.json` into `appsscript.json`. The manifest turns on the **Google Calendar API** service and asks only to see and edit calendar events.
4. Project Settings → **Script Properties** → add `SECRET` with a long random value (`openssl rand -hex 32`).
5. Choose `tryIt` and **Run**. Google asks for permission once (for a personal account: Advanced → Go to DayFlow Meet Links). The log shows a test Meet link; delete the test event from the calendar.
6. **Deploy → New deployment**, type **Web app**. Description: *DayFlow server makes Google Meet links for online meetings*. Execute as: **Me**. Who has access: **Anyone**. The secret keeps others out.
7. Copy the **Web app URL** (it ends in `/exec`). Set it as `MEET_SCRIPT_URL`, and the secret as `MEET_SCRIPT_SECRET`, in `apps/web/server/.env` and on Render.

After changing the script, use **Deploy → Manage deployments → Edit → New version**, so the URL stays the same. Without the two values the server refuses to save online meetings and says so.
