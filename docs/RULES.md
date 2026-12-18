# Rules — DayFlow (every app)

How code is written in every DayFlow app, for every agent and developer. App-specific rules: [web](./web/RULES.md) · [mobile](./mobile/RULES.md). When two options work, pick the simpler one.

## Code
- Simple first: the simplest clear solution that is correct and production-ready, and that a beginner can follow. Add an abstraction, helper, hook, layer or dependency only when something needs it now. Repetition is fine when it reads better.
- One function, one job. Early returns instead of nested conditions. Native language features before libraries.
- Source files stay under 120 lines, split by real responsibility rather than to hit the number. Each app's RULES lists its exemptions. The Stop hook checks changed files.
- Handle loading, empty, error, invalid and disabled states on purpose. Never swallow an error.
- Make the existing app simpler, not different: reuse working patterns, no unrelated refactors.

## One source of truth
- Brand values (name, tagline, descriptions, portal names, assistant name) come from `brand_manifest.js` at the repo root: web reads it through `src/constants/brand/brandManifest.js`, mobile through the generated `brand_manifest.dart` (run `bun run brand:generate` in `apps/web/client` after edits). Never type them into code.
- Design tokens come only from [theme.json](../shared/brand/theme.json). After colour changes run `bun run theme:generate` in `apps/web/client`, then regenerate logos and icons (see [web DESIGN](./web/DESIGN.md)).

## Security and scope
- App work never changes the database: no schema, RLS or data edits. The one exception is a migration the owner asked for, written append-only in `scripts/migrations/` and applied through the Supabase MCP connector as [DATABASE.md](./DATABASE.md#applying-migrations) describes.
- Access is decided on the server, never in the UI: in Express, for every app ([web RULES](./web/RULES.md#server)). Apps never talk to Supabase themselves. Owners by `user_id` / `owner_user_id`; clients only through portal access ([DATABASE.md](./DATABASE.md#client-portal)); clients write activities only with `raised_by = 'client'`.
- Auth redirect paths stay exactly as listed in [web ARCHITECTURE](./web/ARCHITECTURE.md#auth-redirect-paths). Use Supabase Auth sessions. Follow [SECURITY.md](./SECURITY.md).
- Never commit `.env`, `env.json`, credentials or keys. Build only what [PRD.md](./PRD.md) covers, and check the impact before anything destructive.

## Done means verified
- Run the checks in the app's `CLAUDE.md` and look at the changed screens before calling work done.
- Update the app's `TASKS.md`, `MEMORY.md` and any doc the change affects. Never mark work done without verifying it.
