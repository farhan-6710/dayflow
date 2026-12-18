# PRD — DayFlow

**Organize your day. Elevate your flow.**

A workspace for freelancers to run clients, projects, tasks, notes, reminders and client requests in one place. One Supabase project serves web, desktop and mobile.

## Users

| User | Entry | Needs |
|------|-------|-------|
| Workspace owner | `/workspace` (web / desktop) | Run client work, personal tasks and daily ops |
| Client | `/client-portal` | Follow shared projects; raise tasks and meetings, join video calls, chat with the freelancer |

## Platforms

| Surface | Status |
|---------|--------|
| Web (`apps/web/client`, API in `apps/web/server`) | Shipped — workspace, client portal, public site |
| Desktop (Tauri in `apps/web/client/src-tauri`) | Shipped builds — [releases](https://github.com/farhan-6710/dayflow/releases) |
| Mobile (`apps/mobile`, Flutter) | Built, not released — workspace and client portal on the same API as web. Not on it: the assistant, note images, portal access switch; video calls open in the browser |

## Requirements

**Shared**

- One database, untouched by app work. Existing accounts and data keep working.
- Google OAuth and email/password auth. Desktop returns via `dayflow://`.
- Brand copy only from `brand_manifest.js` (repo root). Theme tokens only from `shared/brand/theme.json`.

**Workspace**

- Dashboard, tasks calendar, projects and notes, clients (with private notes), client activities (tasks, video meetings, chat with reactions), reminders, notifications, analytics, settings, Flowy assistant.
- Light and dark theme, responsive layouts, loading / empty / error states, confirmed deletes, mutation toasts.

**Client portal**

- Dashboard, shared projects from every freelancer (with their name), raise activities, analytics, settings.
- Access starts only when the freelancer turns on "Portal access" for the client and confirms the email. Clients never own projects.

**Public site**

- Marketing pages at `/`, `/features`, `/how-it-works`, `/about`, `/contact`.

## Out of scope (for now)

- Changing schema, RLS or migrations from app work (only when the owner asks, applied through the Supabase connector).
- Server-side reminder / task notification jobs and transactional product email.
- Mobile push.
- Screen sharing and meetings with more than two people.

## Success

- Web and desktop match the product above against real data.
- Client portal works with a real client login.
- Mobile UI matches the reference image (`apps/mobile/images/DayFlow Mobile App Showcase.png`); every screen uses the same API as web.

## Docs

[DATABASE.md](./DATABASE.md) · [RULES.md](./RULES.md) · [MEMORY.md](./MEMORY.md) · [Web architecture](web/ARCHITECTURE.md) · [Web design](web/DESIGN.md) · [Web tasks](web/TASKS.md) · [Mobile architecture](mobile/ARCHITECTURE.md) · [Mobile design](mobile/DESIGN.md) · [Mobile tasks](mobile/TASKS.md)
