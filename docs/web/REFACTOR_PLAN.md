# Simplicity-First Refactor — DayFlow (web)

Make the existing web app simpler, not different: same features, same UI, same data, easier code. Rules: [RULES.md](./RULES.md). Progress: [TASKS.md](./TASKS.md).

**Scope:** `apps/web` (workspace, client portal, public site, Tauri desktop shell) and the `assistant` Edge Function. **Mobile (`apps/mobile`) is out of scope for now.** No database, RLS or migration changes.

**Working agreement:** seven phases, one at a time. After each phase the checks below pass, docs and [TASKS.md](./TASKS.md) are updated, and work stops so the owner can review and commit to `main` before the next phase starts. Anything that could change behaviour, data, integrations or security is asked about first.

## Audit (2026-12-07)

**Baseline:** `bun run lint`, `bunx tsc -b --noEmit` and `bun run build` pass. No automated tests exist.

**Files over 120 lines (29 in `src`, excluding shadcn `shared/ui`):**

| Lines | File |
|------:|------|
| 515 | `shared/types/components.ts` |
| 367 | `services/clientActivitiesService.ts` |
| 254 | `features/site/utils/gridBeams.ts` |
| 251 | `index.css` |
| 236 | `app/router.tsx` |
| 219 | `features/workspace/projects/pages/ProjectDetailPage.tsx` |
| 207 | `features/workspace/tasks/hooks/useTasksCalendar.ts` |
| 206 | `features/workspace/client-activities/hooks/useClientActivities.ts` |
| 201 | `features/workspace/client-activities/components/ClientActivitiesBlock.tsx` |
| 194 | `shared/unsaved-changes/UnsavedChangesProvider.tsx` |
| 121–170 | 19 more: `ClientDetailPage`, `assistantTools`, `useProjectDetail`, `authService`, `useProjectNotePage`, `notesService`, `ProjectNotePage`, `shared/types/types.ts`, `useProjectsManagement`, `projectsService`, `FeatureSatellite`, `HeroSatellites`, `ProcessVignette`, `activityFormUtils`, `useAssistant`, `AuthProvider`, `ReminderDialog`, `TasksCalendarPage`, `TaskCompletionChart` |

Scripts over 120 lines: `scripts/seed-present-month-tasks.ts` (268), `scripts/seed-november-tasks.ts` (182), `scripts/generate-brand-icons.py` (148).

**Complexity to review:**

- 13 `createContext` calls.
- 49 `useEffect`s.
- 56 hooks.
- About 100 type casts using `as`.
- 44 `console.error` calls, to check against the "never silently swallow errors" rule.
- `shared/` has 16 subfolders, some holding only 1–3 files.
- Several 2–7 line constant or helper files that could merge into their only user.
- The unsaved-changes system is 6 files.
- One prop-types file (`components.ts`, 515 lines) holds the props for every feature.
- 2 old redirect routes (`/admin-portal`, old project URLs) to confirm before removing.

**Already right:** Supabase only through `services/`; no `any`; one cross-feature import (layouts use assistant, notifications, reminders).

**Docs gaps:** no `docs/SECURITY.md`; no web `.env.example`; `CLAUDE.md` is 102 lines (target under 40); `RULES.md` lacks the hard 120-line rule and the full rule set.

## Decisions

1. **Brand source stays `brandManifest.json`** at the repo root (read by Vite, `src/shared/brand/brandManifest.ts` and the Dart generator). No `brand_manifest.ts`.
2. **Docs layout stays** shared `docs/` plus `docs/web/`. Add `docs/SECURITY.md`. `docs/web/TASKS.md` tracks this refactor.
3. **Web only.** Mobile is skipped until the owner asks.
4. **No new test framework.** Each phase is verified with lint, type-check, build and a browser smoke test with the demo account on `localhost:5173`.

## Phases

### Phase 1 — Docs and standards (no code changes) — done 2026-12-07

- [x] Rewrite `docs/web/RULES.md` with every mandatory rule: simplicity first, the hard 120-line limit, naming, folders, one source of truth, UI/UX, functions/state/errors, TypeScript, security and scope, workflow, and the final engineering principle.
- [x] Cut `CLAUDE.md` to under 40 lines: description and stack, commands, read-first list (`brandManifest.json` and the docs), the 5 non-negotiable rules.
- [x] Add `docs/SECURITY.md`: auth, RLS, secrets, the public demo account, the desktop deep link.
- [x] Add `apps/web/.env.example` (names only).
- [x] Make `README.md` minimal and complete for web.
- [x] Put the audit findings and phase tasks in `docs/web/TASKS.md`.
- [x] List every file allowed over 120 lines and why (generated, shadcn, CSS if kept).

### Phase 2 — Shared layer and app shell — done 2026-12-07

- [x] Split `shared/types/components.ts` (515 → 90 lines): each prop type now lives in the one component that uses it; only 8 types shared by several files stay.
- [x] Split `app/router.tsx` (236 → 18 lines) into `app/routes/` (site, OAuth, workspace and its lazy pages, client portal) and `index.css` (251 → 63 lines) into `src/styles/` (theme transition, assistant, surfaces, site).
- [x] Unsaved-changes system kept (it guards in-app navigation, tab close and desktop window close); its provider (194 → 120 lines) now uses `useUnsavedRegistry`, `useBeforeUnloadGuard` and `useDesktopCloseGuard`. Behaviour unchanged.
- [x] Tiny files reviewed: almost all are shared constants with several importers, so they stay; the two single-use helpers (`activityDisplay.ts`, `LegacyProjectRedirect.tsx`) are handled with their features. `shared/` folders left as they are (moving them would only change imports).
- [x] Contexts reviewed: 6 app contexts (the audit's 13 included shadcn primitives); each is needed (auth, user settings, client portal, breadcrumbs, unsaved changes, skeleton).
- [x] Legacy redirect routes (`/admin-portal/*`, `/workspace/projects`, `/projects/:id`, `/clients`, `/tasks`, `/calendar`, `/reminders`) removed on the owner's decision. Unknown paths still go to `/workspace` (`WorkspacePathRedirect`) and unknown workspace paths to the dashboard.

### Phase 3 — Services and data — done 2026-12-07

- [x] Split `clientActivitiesService.ts` (367 lines) into `clientActivityTasksService`, `clientActivityMeetingsService` and `clientActivityCallsService`; the shared project join (`withProjectName`, one helper instead of three) and `fetchOpenActivityCounts` stay in `clientActivitiesService` (31 lines).
- [x] `authService` 144 → 108 (password, email and display-name changes moved to `accountService`); `notesService` 141 → 115 (one list query for both lists, row helpers in `noteMapping`); `projectsService` 135 → 106 (row mapping in `projectMapping`; the portal RPC `fetchProjectsForClientPortal` moved to `clientPortalService`). `shared/types/types.ts` 139 → 80, with tasks, reminders, todos and notifications in `shared/types/workItems.ts`. Every service file is now within 120 lines.
- [x] Error handling reviewed: every empty `catch` is intentional and commented (blocked storage, or the hook already toasted). Save functions toast, log and rethrow; submit handlers end with `.catch(() => undefined)` because the user has already seen the error. The one toast without a log (user settings save) now logs too.
- [x] Casts reviewed: most sit at the Supabase boundary, because the client has no generated database types; they stay until types are generated (see TASKS, Later). Casts that narrow a select value are handled per feature in Phase 4.
- [x] No database or RLS changes.

### Phase 4 — Workspace features, one at a time — done 2026-12-07

Order: projects, client activities, tasks calendar, clients, assistant, reminders, dashboard, settings.

- [x] Projects: `ProjectDetailPage` 219 → 95 (`ProjectDetailHeader`, `ProjectDetailSections`, `ProjectDetailsPanel`, `ProjectUnavailable`); `useProjectDetail` 150 → 109 (`useProjectStatusActions`); `ProjectNotePage` 140 → 108 (`NoteUnavailable`, `NoteDetailsPanel`); `useProjectNotePage` 144 → 86 (`useNoteActions`); `useProjectsManagement` 136 → 113 (`useProjectListFilters`).
- [x] Client activities: `useClientActivities` 210 → 100 (`buildActivityRows` in `utils/activityRows.ts`, `useActivityRowActions`; the single-use `activityDisplay.ts` merged in); `ClientActivitiesBlock` 201 → 107 (`ActivityBlockHeading`, `ActivityGroups`, `ActivityDialogs`, the three copy-pasted delete handlers now one); `activityFormUtils` 127 → 120; tab list and skeleton cells moved into `constants/activityOptions.ts`.
- [x] Tasks calendar: `useTasksCalendar` 207 → 94 (`useCalendarNavigation`, `useTaskMutations`); `TasksCalendarPage` 121 → 111 (`TaskStatusLegend`).
- [x] Clients: `ClientDetailPage` 170 → 119 (`ClientDetailHeader`, `ClientUnavailable`).
- [x] Assistant: `assistantTools` 164 → 28 (dispatcher) plus `assistantRecordTools`, `assistantScheduleTools`, `assistantToolHelpers`; `useAssistant` 126 → 114 (`trimHistory` moved to `assistantSession`). The todos link now uses `WORKSPACE_DASHBOARD_PATH` instead of a hard-coded path.
- [x] Reminders: `ReminderDialog` 122 → 93 (`ReminderDaysPicker`). Dashboard: `TaskCompletionChart` 121 → 94 (`CompletionAreaChart`). Settings: already within the rules.
- [x] Select-value casts removed: `OptionDropdown` and `PillTabs` are generic over their value type, so six call sites no longer cast. Spacing glitches (`==="`, `?"`) fixed in `ClientDetailPage`, `TaskBlock` and `ShellNavLink`.
- [x] Every workspace file is within 120 lines. Behaviour unchanged; lint, type-check and build pass. Signed-in screens still need a manual click-through (the browser pane cannot reach Supabase).

### Phase 5 — Public site, client portal, scripts, final checks — done 2026-12-07

- [x] Site: `gridBeams.ts` 254 → 66 (run loop) plus `beamGrid` (geometry), `beamMotion` (how beams move) and `beamDraw` (painting); `FeatureSatellite` 133 → 35 (`FeatureSatelliteBody`); `HeroSatellites` 132 → 78 (`HeroTimeTracker`, `HeroNotificationRow`); `ProcessVignette` 128 → 19 (`ProcessScene`). No logic changes.
- [x] `AuthProvider` 125 → 118: imports and one comparison (`isSameUser`) tidied, no logic change.
- [x] Client portal reviewed: 23 files, largest 81 lines; it only imports the shared `client-activities` feature and loads projects through the portal RPC. No changes needed.
- [x] Scripts: `seed-november-tasks.ts` (and `seed:nov-tasks`) removed, since `seed-present-month-tasks` covers any month with `SEED_YEAR` / `SEED_MONTH`; that script is 106 lines with helpers in `scripts/seed-tasks/`. `generate-brand-icons.py` 148 → 87 with drawing helpers in `brand_icon_render.py`; its output is byte-identical.
- [x] Every source file in `apps/web/src` and every script is now within 120 lines (shadcn `shared/ui` and generated files exempt).
- [x] Lint, type-check and build pass. Browser: public site at 1440px and 375px, light and dark, no horizontal overflow, no console errors; beams, hero cards (ticking timer, rotating notifications), feature cards and all four process scenes render. Signed-in screens still need a manual click-through.

### Phase 6 — Final clean-up: only what the web app needs — done 2026-12-07

- [x] Unused code: no unreachable files remain; 33 exports used only inside their own file are no longer exported, and one unused type (`BrandManifest`) was removed. Every custom CSS utility and keyframe is used.
- [x] Unused assets: `design/images/` (34 PNG masters no script reads), `design/sheets/`, and `public/.htaccess` (Apache leftover; Vercel uses `vercel.json`). `design/brand/` stays: the icon generator, recolour script, share card and README use it. `design/` went from 19 MB to 2 MB.
- [x] Dependencies and scripts: every dependency is used. Removed `shared/brand/theme.ts` and its generator branch (made for the removed React Native app, read by nothing) and the bare `tauri` package script (`tauri:dev` / `tauri:build` remain).
- [x] Performance: pages are lazy per route; images are WebP, the largest 107 KB. The entry chunk (~540 KB, ~175 KB gzipped) is React DOM, React Router, Framer Motion, date-fns and sonner; splitting it further means lazy-loading the portal shells, which risks the page-transition behaviour, so it is left as is.
- [x] Every source file and script is within 120 lines (or a listed exemption) and has a clear job.
- [x] Lint, type-check and build pass; public site checked in the browser. Docs, `TASKS.md` and `MEMORY.md` updated.

### Phase 7 — Database: simple, clean and minimal — done 2026-12-07

Details: [DB_REFACTOR_PLAN.md](../DB_REFACTOR_PLAN.md). The owner-approved exception to "apps never change the database".

- [x] Owner took a full backup (`pg_dump`) to `~/my-work/backups/dayflow/2026-12-07/`, recorded in [DATABASE.md](../DATABASE.md#backups).
- [x] `archive/041_apply_pending.sql`: the never-applied intent of 038 and 039.
- [x] `archive/042_indexes.sql`: foreign-key indexes added, redundant and unused ones dropped.
- [x] `archive/043_reach_baseline.sql`: unused tables and columns dropped, RLS with `(select auth.uid())`, portal functions closed to `anon`, `handle_updated_at` `search_path` fixed, stale names tidied.
- [x] Clean baseline `scripts/migrations/001`–`005` (old chain in `archive/`) and loader `scripts/db/load_backup.py`; index, trigger and policy names checked against live.
- [x] Web: `services/db.ts` no longer selects the dropped reminder columns or table. Column renames skipped by the owner's decision.
- [x] Lint, type-check and build pass; advisors down from 14 to 6 security warnings.
- Open for the owner (see the DB plan): rehearse a rebuild on a throwaway database, ship a new desktop release, turn on leaked-password protection, reset the database password, sign-in tests as owner and client.

## Checks for every phase

```bash
cd apps/web
bun run lint
bunx tsc -b --noEmit
bun run build
```

Then a browser smoke test with the demo account (workspace and client portal pages touched by the phase), in light and dark, at phone and desktop widths.
