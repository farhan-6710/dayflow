# DayFlow

Freelancer workspace on one Supabase project (Auth, Postgres, RLS, one Edge Function): a web app with a Tauri 2 desktop shell (`apps/web/client`), its Express API (`apps/web/server`) and a Flutter app for Android and iOS (`apps/mobile`). Each app has its own `CLAUDE.md` with its commands; it loads when you work in that folder.

Stack: Vite, React 19, JavaScript, Tailwind CSS 4, shadcn/ui, Tauri 2; Express; Flutter; Supabase; Bun.

@docs/RULES.md

## Read when the task needs it

- Scope and requirements: `docs/PRD.md`
- Auth, secrets, data protection: `docs/SECURITY.md`
- Schema, migrations, backups: `docs/DATABASE.md`
- Web or mobile structure, design, tasks: `docs/web/`, `docs/mobile/`
- Feature audits and plans (client communication, projects): `docs/audits/`
- Brand values: `brand_manifest.js` · Design tokens: `shared/brand/theme.json`
- Status, decisions and ops: `docs/MEMORY.md`

Changes in `supabase/functions` follow `docs/web/RULES.md`. After each change, update the app's `TASKS.md` and any doc the change affects.
