# DayFlow web, desktop and server

From `apps/web/server`:

```bash
bun run dev              # http://localhost:4000, needs .env (copy .env.example)
```

From `apps/web/client`:

```bash
bun run dev              # http://localhost:5173, needs the server
bun run lint
bun run test             # Vitest, in test/
bun run build
bun run tauri:dev        # desktop app
```

Before calling work done: lint, test, build, and a look at the changed pages on phone and desktop, in light and dark.
