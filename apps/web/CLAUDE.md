# DayFlow web and desktop

- `client/`: Vite, React 19, JavaScript, Tailwind 4, shadcn/ui, Tauri 2 desktop shell. http://localhost:5173
- `server/`: Express 5 API with `pg`, JavaScript, run by Bun. http://localhost:4000

@../../docs/web/RULES.md

## Commands (Bun; no automated tests yet)

From `apps/web/server`:

```bash
bun run dev              # http://localhost:4000, needs server/.env
```

From `apps/web/client`:

```bash
bun run dev              # http://localhost:5173, needs the server running
bun run lint
bun run build            # fails if generated theme or brand files are stale
bun run theme:generate   # after editing shared/brand/theme.json
bun run brand:generate   # after editing brand_manifest.js
bun run icons:generate   # after changing public/logo-*-icon.webp
bun run tauri:dev        # desktop app
```

Verify before claiming done: lint, build, and a browser check on phone and desktop, light and dark.

Read when the task needs it: `docs/web/ARCHITECTURE.md`, `docs/web/DESIGN.md`, `docs/web/TASKS.md`, `docs/web/MEMORY.md`.
