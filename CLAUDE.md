# DayFlow

Freelancer workspace with a portal for their clients, on one Supabase project (logins, Postgres, images): a web app with a Tauri 2 desktop shell (`apps/web/client`), a Flutter app for Android and iOS (`apps/mobile`), and the Express API both use (`apps/web/server`). Each app has its own `CLAUDE.md` with its commands; it loads when you work in that folder.

Stack: Vite, React 19, JavaScript, Tailwind CSS 4, shadcn/ui, Tauri 2; Express; Flutter; Supabase; Bun.

@docs/RULES.md

## Read when the task needs it

- Scope and requirements: `docs/PRD.md`
- Auth, secrets, data protection: `docs/SECURITY.md`
- Schema, migrations, backups: `docs/DATABASE.md`
- Web or mobile structure, design, tasks: `docs/web/`, `docs/mobile/`
- Proposed renames, waiting for the owner: `docs/NAMING_PLAN.md`
- Brand values: `brand_manifest.js` · Design tokens: `shared/brand/theme.json`
- Status, decisions and ops: `docs/MEMORY.md`

After each change, update the app's `TASKS.md` and any doc the change affects.
