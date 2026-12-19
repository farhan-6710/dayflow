# DayFlow

Freelancer workspace with a portal for their clients.

- `apps/web/client`: React 19 + Vite web app, also the Tauri desktop app
- `apps/web/server`: Express API that every app uses
- `apps/mobile`: Flutter app for Android and iOS
- Supabase: logins, Postgres and note images. Only the server talks to it

Plain JavaScript, Tailwind 4, shadcn/ui, Bun. Each app has its own `CLAUDE.md` with its commands.

@docs/RULES.md

## Read when the task needs it

- What we build: `docs/PRD.md` · What is left: `docs/TASKS.md`
- How it works: `docs/web/ARCHITECTURE.md`, `docs/mobile/ARCHITECTURE.md`
- How it looks: `docs/web/DESIGN.md`, `docs/mobile/DESIGN.md`
- Hosting: `docs/DEPLOY.md`
- Tables and migrations: `docs/DATABASE.md` · Login, access and secrets: `docs/SECURITY.md`
