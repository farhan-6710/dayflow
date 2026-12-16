# DayFlow

Freelancer workspace on one Supabase project (Auth, Postgres, RLS, one Edge Function): a web app with a Tauri 2 desktop shell (`apps/web`), and a Flutter app for Android and iOS (`apps/mobile`, in active development, moving from sample data to Supabase screen by screen). Each app has its own `CLAUDE.md` with its rules and commands; it loads when you work in that folder.

## Read before work
Brand copy: `brandManifest.json` (repo root). Tokens: `shared/brand/theme.json`. When docs conflict, `docs/RULES.md` wins.

@docs/RULES.md
@docs/MEMORY.md

Read these when the task touches them: [PRD](docs/PRD.md) (scope), [SECURITY](docs/SECURITY.md), [DATABASE](docs/DATABASE.md) (schema, migrations, backups). Changes in `supabase/functions` follow [web RULES](docs/web/RULES.md).

## Non-negotiable

1. Simplicity first (KISS + YAGNI): no needless layers, wrappers, hooks or helpers.
2. No source file over 120 lines (exemptions listed in each app's `RULES.md`).
3. No secrets in code or the client; never change the database, RLS or auth redirect paths. Owner-requested migrations only, applied through the Supabase MCP connector (`docs/DATABASE.md#applying-migrations`).
4. Nothing outside the existing PRD scope.
5. Update the app's `TASKS.md`, `MEMORY.md` and affected docs after every phase; verify before claiming done (checks are in each app's `CLAUDE.md`).
