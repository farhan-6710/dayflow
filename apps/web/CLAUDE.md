# DayFlow web and desktop

Vite, React 19, TypeScript, Tailwind 4, shadcn/ui, Tauri 2 desktop shell.

@../../docs/web/RULES.md

## Commands (from `apps/web`, Bun; no automated tests yet)

```bash
bun run dev              # http://localhost:5173
bun run lint
bun run typecheck
bun run build            # fails if generated theme or brand files are stale
bun run theme:generate   # after editing shared/brand/theme.json
bun run brand:generate   # after editing brand_manifest.ts
bun run icons:generate   # after changing public/logo-*-icon.webp
bun run tauri:dev        # desktop app
```

Verify before claiming done: lint, typecheck, build, and a browser check on phone and desktop, light and dark.

Read when the task needs it: `docs/web/ARCHITECTURE.md`, `docs/web/DESIGN.md`, `docs/web/TASKS.md`, `docs/web/MEMORY.md`.
