# Tasks — DayFlow (web)

`[x]` done · `[ ]` to do. Product: [PRD](../PRD.md) · Structure: [ARCHITECTURE](./ARCHITECTURE.md).

## Refactor (simplicity first) — done 2026-12-07

Seven phases: docs and standards, shared layer, services, workspace features, site and portal, clean-up, database. Decisions are in [MEMORY.md](./MEMORY.md); the per-phase plan is in git history (commit `f5cdc0d` and before).

## Refactor to the Cafe Portal style — done 2026-12-18

Goal: the web app reads like the owner's Cafe Portal client. KISS and YAGNI first; repeated code is fine when it reads better. No change to features, design or the database. Comes before the Express backend (next task), which will only need to replace what is inside `services/`.

What Cafe Portal does, and DayFlow will do too:

- Folders by kind, then by area: `components/dashboard/`, `types/dashboard/`, `services/tasks/`. The same area name in every folder.
- A page reads top to bottom: state, `useQuery`, `useMutation`, loading, error, values, one `return`. No hook that hides a whole page.
- A component that changes data owns its own `useMutation`. Forms keep plain `useState` per field.
- One component per file, default export. One plain comment above each step.

Phases (typecheck after each):

- [x] 1. Move files: `features/` and `shared/` become `pages/`, `components/`, `hooks/`, `services/`, `types/`, `constants/`, `utils/`, `providers/`
- [x] 2. TanStack Query, `constants/shared/queryKeys.ts`; remove `useLoadData` and the notifications window event
- [x] 3. Workspace pages and forms: queries and mutations in the page or component that uses them; remove the page hooks and `useDialogForm`
- [x] 4. Client portal, account, settings and sign-in forms, the same way
- [x] 5. Split files that hold several components; props types beside their component; `{condition && <X />}` instead of `? : null`
- [x] 6. Lint, typecheck, build, browser check; update the docs

## Client portal access and new tables — live since 2026-12-18

- [x] Portal access switch, one project list across freelancers, `df_` tables (migrations 007 and 008)
- [ ] Test live with four logins and the direct API attacks in [PORTAL_ACCESS.md](../PORTAL_ACCESS.md), then delete that file
- [ ] New desktop and mobile builds: the installed ones still use the old tables

## Express backend — built 2026-12-18, not live

- [x] `apps/web/client` and `apps/web/server`; every database read and write goes through the API
- [x] Checked against an in-memory Postgres with the real migrations: 176 API checks, every page of both portals
- [ ] Owner: create `server/.env`, move `apps/web/.env` to `client/.env`, and try both portals on the live database
- [ ] Choose a host for the server, then set `VITE_API_URL`, `CLIENT_ORIGIN` and the desktop CSP. Do not merge to `main` before that
- [ ] Rate limiting on the server, once hosted

## UI/UX pass — started 2026-12-08

One phase at a time; the owner commits after each.

- [x] Phase 1: project chips show the project's initials on its colour (every `ProjectChip`), project list rows are numbered
- [x] Phase 2: underlined tabs replace the pill tabs (section, status-filter and activity-type tabs)
- [x] Phase 3: project detail page puts Project Details first and a slimmer Notes card beside it
- [x] Phase 4: note page gets a Markdown block editor with Markdown (source) and Preview tabs; image uploads through the `note-images` bucket (migration 006, applied 2026-12-08)

## Done

- [x] Brand manifest moved to `brand_manifest.js` (Dart generator runs with Bun); docs trimmed; `typecheck` script and Claude guardrails added (2026-12-16)
- [x] Web rebuild: Vite + React 19 + TypeScript, theme, shell, both portals
- [x] Auth: email/password, Google OAuth, demo login dialog, client portal link
- [x] Workspace: dashboard, tasks calendar, projects + notes, clients + chat, activities, reminders grid, notifications, analytics, settings
- [x] Client portal: dashboard, projects, activities, notifications, analytics, settings
- [x] Public website (`/`, features, how it works, about, contact) with Embla carousels and a faux-UI illustration pass on the home page
- [x] Flowy assistant: Gemini Edge Function, streaming replies, in-browser tools, chat kept in `sessionStorage`
- [x] `user_settings` (page transitions, notification toggles)
- [x] Theme-switch reveal animation, route transitions, sidebar motion
- [x] Project colours resolved from stored `color_hex` (`resolveProjectColor`)
- [x] Desktop (Tauri): builds, branded icons, `dayflow://` deep link, releases on GitHub (now `0.1.17`)
- [x] Responsive, dark mode, a11y, loading / empty / error states
- [x] Install / uninstall docs in [README](../../README.md)
- [x] Sharing and SEO: title, description, canonical, Open Graph / Twitter tags and JSON-LD in static `index.html`, 1200×630 share card, light/dark PNG favicons, apple-touch icon, `robots.txt`, `sitemap.xml`
- [x] Brand manifest moved to the repo root, imported by relative path; `bun run build`, `lint` and `tsc -b` pass

## Needs the owner

- [ ] Click through both portals on the live database after the 2026-12-18 refactor. It was checked against an in-memory stand-in, because Supabase could not be reached from the dev machine
- [ ] Also try there: drag to reorder, Google sign-in, note images, the assistant and the desktop app
- [ ] Try the new note editor with a real note: formatting, "/" blocks, links, image paste/drop/pick in both tabs, switching between Markdown and Preview, and an older plain-text note

- [ ] After deploy, paste the site URL into WhatsApp and opengraph.xyz to confirm the share card, title and description show (WhatsApp caches; a changed image may need a new filename)
- [ ] If a custom domain is used, update `siteUrl` in `brand_manifest.js`, `public/robots.txt`, `public/sitemap.xml` and the card's domain strip (`scripts/share-card/card.html`), then `bun run share-card`

- [ ] Confirm Supabase redirect URLs for `https://dayflow-web-version.vercel.app`
- [ ] Verify client portal with a real client login
- [ ] Install a release build and test Google sign-in (`dayflow://` only works on the installed app)
- [ ] Ship a new desktop release: `0.1.17` reminders fail since `reminders.status` / `category` were dropped (2026-12-07)
- [ ] Rehearse a database rebuild (`001`–`006` + `scripts/db/load_backup.py`) on a throwaway database
- [ ] Turn on leaked-password protection (Supabase → Auth → Passwords) and reset the database password
- [ ] Review public website copy and layout
- [ ] Decide on the backend / database items below; they conflict with "apps never change the DB" unless the owner asks:
  - Server-side reminder and notification jobs (today: browser timer while a tab is open)
  - Creating task notifications (type exists; nothing writes them)
  - Transactional product email and richer notification preferences
  - Client-side chat in the portal (may need RLS changes)
  - Mobile push events

## Later

- [ ] Desktop notifications (`tauri-plugin-notification`); on Windows/Linux also `tauri-plugin-single-instance` for the sign-in link
- [ ] Release automation (tag to GitHub Release with `.dmg` / `.exe`)
- [ ] Read `productName` and window title in `src-tauri/tauri.conf.json` from `brand_manifest.js` (a build step; they are hard-coded `DayFlow` today)
- [ ] Move the long marketing copy in `constants/site/` (`homeContent`, `featuresContent`, `faqContent`) into the manifest or keep it as page copy by decision; only name, tagline and descriptions come from the manifest today
- [ ] Automated tests (none today)
- [ ] Generate Supabase database types (`supabase gen types typescript`) so services can drop their row casts; read-only, no schema change
- [ ] Real testimonials / founder photo on the site only if the owner wants them (needs consent)

## Mobile

Tracked in [mobile TASKS](../mobile/TASKS.md).
