# DayFlow web and desktop

Vite, React 19, TypeScript, Tailwind 4, shadcn/ui, Tauri 2 desktop shell.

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

Verify before claiming done: lint, type-check, build, and a browser check on phone and desktop, light and dark.

@../../docs/web/RULES.md
@../../docs/web/MEMORY.md

Read when the task touches them: [ARCHITECTURE](../../docs/web/ARCHITECTURE.md), [DESIGN](../../docs/web/DESIGN.md), [TASKS](../../docs/web/TASKS.md).
