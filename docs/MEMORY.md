# Memory — DayFlow (shared)

Short durable facts and ops for every app. App detail: [web MEMORY](web/MEMORY.md) · [mobile MEMORY](mobile/MEMORY.md).

## Status

- Web: the live site works, on the version before Express. The Express version waits for a server host. Steps: [web TASKS](web/TASKS.md).
- Desktop: released builds use the old tables and need a new build.
- Mobile: Flutter, not released. Everything goes through the Express API; not tried on a phone yet. See [mobile TASKS](mobile/TASKS.md).

## Decisions

- One Supabase project for all apps. Apps never change the database.
- 2026-12-18: new, smaller `df_` tables replaced the old ones. Those stay as `old_…` until the owner drops them.
- 2026-12-18: web and desktop go through an Express API. The owner chose to keep the Supabase database instead of moving to Neon. Mobile followed on 2026-12-19, so no app talks to Supabase itself.
- 2026-12-18: client, server and `brand_manifest.js` are plain JavaScript.
- 2026-12-18: the assistant moved from a Supabase Edge Function into Express. The old function stays online until the Express version is live, because the live site uses it.
- `project_for`: empty means personal, an id means that client. `raised_by`: `workspace` or `client`.
- Times are stored as text like `"10:00 AM"`, so web and mobile agree.
- Signing out ends the session on that device only, so the shared demo account stays signed in elsewhere.

## Ops

- Web: https://dayflow-web-version.vercel.app (Vercel, redeploys on push to `main`). Desktop: [GitHub Releases](https://github.com/farhan-6710/dayflow/releases).
- `bun run build` fails when the generated theme or the mobile brand file is out of date.
- Migrations: written in `scripts/migrations/`, applied through the Supabase connector when the owner asks ([DATABASE.md](DATABASE.md#applying-migrations)).
- A Stop hook in `.claude/` checks changed files: 120 lines at most, and lint.
