# Memory — DayFlow (web)

Short durable facts for web and desktop. Shared decisions: [docs/MEMORY.md](../MEMORY.md). Work left: [TASKS.md](./TASKS.md).

## Status

- Web and public site are shipped. Desktop is at `0.1.17` (`src-tauri/tauri.conf.json`), published on [GitHub Releases](https://github.com/farhan-6710/dayflow/releases).
- The old web tree is recoverable from git commit `b1335f3` if needed.

## Decisions

- 2026-12-07 simplicity-first refactor (seven phases, plan in git history): web only, mobile skipped for now. Brand source stays `brandManifest.json` (Vite, web and the Dart generator read it), not a `brand_manifest.ts`. Docs keep the shared `docs/` plus `docs/web/` layout; `docs/SECURITY.md` added. No test framework added; each phase is checked with lint, type-check, build and a browser smoke test. Hard limit of 120 lines per source file, with exemptions listed in [RULES.md](./RULES.md#2-file-size-hard-rule).

- Phase 2 (2026-12-07): prop types moved into their components; routes split per portal under `app/routes/`; CSS split under `src/styles/` (Tailwind v4 bundles the `@import`s, so `@utility` rules there still work). The unsaved-changes system is kept on purpose: it is the only guard for in-app navigation, tab close and desktop window close.
- Phase 3 (2026-12-07): client-activity services split per type; account changes in `accountService`; project and note row helpers in `projectMapping` / `noteMapping`; portal project fetch lives in `clientPortalService`; task, reminder, todo and notification types in `shared/types/workItems.ts`. Old redirect routes (`/admin-portal`, `/workspace/projects` and friends) were removed on the owner's decision.
- Phase 4 (2026-12-07): big pages and hooks now delegate to small, named pieces in the same feature (header, sections, "unavailable" state, actions hook). `OptionDropdown` and `PillTabs` (now `UnderlineTabs`) take a value type parameter, so callers get typed values without casts.
- Phase 5 (2026-12-07): the hero grid beams are four small modules (`beamGrid`, `beamMotion`, `beamDraw`, `gridBeams`). The November-only seed script was removed; use `SEED_YEAR=2026 SEED_MONTH=11 bun run seed:present-month-tasks` for any past month.
- Phase 6 (2026-12-07): removed `shared/brand/theme.ts` (generated for the old React Native app, read by nothing), `public/.htaccess` (Apache; Vercel uses `vercel.json`), `design/images/` and `design/sheets/`, and the bare `tauri` package script. Exports used only inside their own file are no longer exported. The entry chunk (~540 KB, ~175 KB gzipped) is the framework itself (React DOM, React Router, Framer Motion, date-fns, sonner); pages are already lazy per route, so no low-risk split remains.
- Phase 7 (2026-12-07): the database moved to a clean baseline, `scripts/migrations/001`–`005` (the old 001–043 chain is in git history before this clean-up). Unused `reminder_occurrences`, `expo_push_tokens`, `clients.portal_enabled`, `reminders.status` and `reminders.category` were dropped; column names were kept on purpose so desktop builds keep working. Backup loader: `scripts/db/load_backup.py`. Live got there through three reviewed migrations (pending 038/039 intent, foreign-key indexes, then drops, RLS `(select auth.uid())` and portal functions closed to `anon`); index, trigger and policy names were checked against live. Owner kept the column names (`project_for`, `owner_user_id`, `eta_*`), the three activity tables and display-text times.
- Sharing metadata lives in static `index.html`, filled from `brandManifest.json` (`siteUrl`, `seo`, `logo`). Absolute URLs use the Vercel URL from the README; no custom domain is assumed.
- Browser-tab icons: PNG light/dark via `prefers-color-scheme` links. `ThemeEffects` still swaps only the `.ico` fallback link (`data-app-theme`), so it cannot overwrite the PNG links.

- UI/UX pass, Phase 1 (2026-12-08): `ProjectChip` takes the project `name` and shows its initials (`getInitials`) in the project colour with a 2px tinted border on `bg-card`, fully rounded (`rounded-full`) (owner preferred this to a solid colour fill) instead of a folder icon, everywhere a project chip appears. Project list numbers count across pages (`rangeStart + index`), so they follow the current filter and order. The clients list uses the same numbering (in the company cell).
- UI/UX pass, Phase 2 (2026-12-08): `PillTabs` became `UnderlineTabs`, using the shadcn `line` tab variant. Every tab set uses it (detail sections, list status filters, activity types) so tabs look the same everywhere. Detail-page section tabs sit directly on the `border-b` divider, so the active underline lands on it.
- UI/UX pass, Phase 3 (2026-12-08): project detail page has Project Details and Client Activities in the main column and Notes plus Reference Links in a 24rem rail. Note rows show only drag handle, title and actions; the category filter was dropped (search still matches the category name).
- UI/UX pass, Phase 4 (2026-12-08): notes are Markdown in the same `notes.body` column (no schema change for text). The note page uses Tiptap with the official Markdown extension (`hooks/useMarkdownEditor.ts`): Markdown shortcuts, a "/" block menu on an empty line, a selection menu (bold, italic, strikethrough, inline code, link) and images. Two tabs over the same text, not stored: Preview (the rendered note, still editable, the default, listed first) and Markdown (raw source in a text area). Images upload from either tab (paste or drop; Preview also via "/"); an upload that finishes after a tab switch still lands in the text. `markedOptions.breaks` keeps single line breaks of older plain notes; an unedited note never saves, because the body only changes on a real edit. Underline is off (no Markdown form). Duplicate and Delete moved into the toolbar's more menu so Save is the one primary action. Styles for the content are Tailwind classes in `NOTE_PROSE_CLASS`, not a CSS file.
- Note images (2026-12-08): pasted, dropped or picked images upload to the public `note-images` bucket under `<user id>/` (migration 006, applied by the owner's request through the Supabase connector) and are stored in the body as Markdown image links.
- 2026-12-08: `styles/surfaces.css` removed. The `project-chip` gradient went with it (chips use plain Tailwind classes; colour swatches in the project form are a flat `backgroundColor`), and the site-only `hero-shine` moved to `styles/site.css`.

- Theme choice is stored locally under `DF-theme`, not in the database.
- Reminder alerts run in the browser (`features/workspace/reminders/hooks/useReminderAlerts.ts`, mounted by `AppLayout`) while a workspace tab is open. There is no server job.
- The completion chart uses `tasks.updated_at`, because there is no completed-at column.
- Projects have only `is_active` (no On Hold or Completed). Notes are Markdown text in `notes.body`.
- The public site has no invented people, reviews or user counts.
- The assistant is named Flowy (see [ARCHITECTURE.md](./ARCHITECTURE.md#assistant-flowy)).
- Desktop id `com.dayflow.app` is kept for releases. `serde_json` must stay in `src-tauri/Cargo.toml`.
- Help & support links to GitHub issues (`shared/constants/support.ts`).
- New notes default to category `general`. Incomplete form submits toast instead of disabling the button with no feedback.
- Shipped images are WebP in `public/`. `apps/web/design/brand/` keeps only the logo masters the icon generator, recolour script, share card and README use; the old PNG masters of icons and illustrations were removed in Phase 6 (recoverable from git history before 2026-12-07).
- Logo icons: `public/logo-{light,dark}-icon.webp` set the framing for every icon. `bun run icons:generate` (`scripts/generate-brand-icons.py`) rebuilds the favicons, apple-touch icon, desktop icons and mobile icons from them without re-centring, reading the same art at full size from `design/brand/logo-{light,dark}-icon.png`; it stops if a master and its webp differ.
