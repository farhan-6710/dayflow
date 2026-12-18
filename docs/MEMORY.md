# Memory — DayFlow (shared)

Short durable facts and ops for every app. App detail: [web MEMORY](web/MEMORY.md) · [mobile MEMORY](mobile/MEMORY.md).

## Status

- Web and desktop are shipped. Remaining owner checks: live deploy redirects, real client login, desktop Google sign-in on an installed build — see [web TASKS](web/TASKS.md).
- Mobile is Flutter, UI-only with sample data first; Supabase later — see [mobile TASKS](mobile/TASKS.md). Expo was removed 2026-11-05.

## Decisions

- One Supabase project for all surfaces. Apps do not change the database.
- `project_for`: `null` = personal, UUID = client. `raised_by`: `workspace` \| `client`. Projects use `is_active`, not archive.
- Theme is not stored per user. Device default + local choice. `df_profiles` holds on/off prefs such as `page_transitions`.
- 2026-12-18: new, smaller `df_` tables replaced the old ones, which stay as `old_…` until the owner drops them. Desktop and mobile builds from before then no longer work.
- 2026-12-18: the web app goes through an Express API (`apps/web/server`), still on the Supabase database. The owner chose this over moving to Neon. Mobile keeps using Supabase directly.
- Stored times are display text like `"10:00 AM"` so web and mobile agree.
- Sign-out uses `scope: "local"` so the shared demo account is not signed out everywhere.

- 2026-12-16: the brand manifest moved from JSON to `brand_manifest.ts` (typed, `as const`); `generate-brand-dart.mjs` now runs with Bun so it can import it. Docs trimmed: each CLAUDE.md loads only its RULES. A Stop hook in `.claude/` checks changed files (120-line limit, typecheck, lint).

- 2026-12-18: the web client, the Express server and `brand_manifest.js` are plain JavaScript (owner decision). Only the `assistant` Edge Function is still TypeScript, until the AI backend replaces it.

## Ops

- Web: https://dayflow-web-version.vercel.app (Vercel, redeploys on push). Desktop: [GitHub Releases](https://github.com/farhan-6710/dayflow/releases).
- Brand manifest lives at the repo root (`brand_manifest.js`). Web imports it by relative path; mobile reads a generated Dart file because Flutter cannot read TypeScript. `bun run build` fails if that file is stale.
- Supabase: migrations the owner asks for are written in `scripts/migrations/` and applied through the Supabase MCP connector (project `woitixlwfncszdmapqll`), then verified; steps in [DATABASE.md](DATABASE.md#applying-migrations). No Drizzle or Supabase CLI migrations. The owner deploys the `assistant` Edge Function (`GEMINI_API_KEY` secret).
- Do not commit `.env` or secrets.
