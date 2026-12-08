# DayFlow

Freelancer workspace. Web app (Vite, React 19, TypeScript, Tailwind 4, shadcn/ui) with a Tauri 2 desktop shell, on one Supabase project (Auth, Postgres, RLS, one Edge Function). `apps/mobile` (Flutter UI preview) is out of scope for now; its docs are in `docs/mobile/`.

## Commands (from `apps/web`, Bun; no automated tests yet)

```bash
bun run dev              # http://localhost:5173
bun run lint
bunx tsc -b --noEmit
bun run build            # fails if generated theme or brand files are stale
bun run theme:generate   # after editing shared/brand/theme.json
bun run brand:generate   # after editing brandManifest.json
bun run icons:generate   # after changing public/logo-*-icon.webp
bun run tauri:dev        # desktop app
```

## Read before work
Brand copy: `brandManifest.json` (repo root). Tokens: `shared/brand/theme.json`. When docs conflict, `docs/RULES.md` wins.

@docs/RULES.md
@docs/web/RULES.md
@docs/PRD.md
@docs/SECURITY.md
@docs/DATABASE.md
@docs/web/ARCHITECTURE.md
@docs/web/DESIGN.md
@docs/web/TASKS.md
@docs/MEMORY.md
@docs/web/MEMORY.md

## Non-negotiable

1. Simplicity first (KISS + YAGNI): no needless layers, wrappers, hooks or helpers.
2. No source file over 120 lines (exemptions listed in `docs/web/RULES.md`).
3. No secrets in code or the client; never change the database, RLS or auth redirect paths. Owner-requested migrations only, applied through the Supabase MCP connector (`docs/DATABASE.md#applying-migrations`).
4. Nothing outside the existing PRD scope.
5. Update `docs/web/TASKS.md` and affected docs after every phase; verify (lint, type-check, build, browser) before claiming done.
