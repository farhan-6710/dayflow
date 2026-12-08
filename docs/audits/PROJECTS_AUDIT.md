# Projects Management — Audit

Date: 2026-12-08 · Scope: `features/workspace/projects`, `services/projectsService.ts`, `notesService.ts`, reference links, `projects` / `notes` tables.

## Where we stand

| Area | Today |
|------|-------|
| Data | `projects`: name, colour, `is_active`, `project_for` (client or personal), `sort_order`. Nothing else. |
| List | Stats, search, status tabs, client/personal filter, drag reorder, pagination, numbered rows. |
| Detail | Header, details panel, notes (drag order), reference links, client activities (client projects only). |
| Notes | Title, body, category, links. Markdown editor + image upload in progress (Phase 4, migration `006`). |
| Quality | Loading / empty / error states, toasts, confirmed deletes, unsaved-changes guard. Solid. |

The code is clean and consistent. The gaps are mostly **product depth** and a few **correctness** issues.

## Issues (fix first)

| # | Issue | Where | Fix |
|---|-------|-------|-----|
| 1 | Delete dialog says "also deletes all of its notes", but the cascade also deletes **reference links and every client activity** (tasks, meetings, calls the client raised too). | `ProjectsManagementPage`, `ProjectDetailPage` | Name everything that goes. Suggest "Mark inactive" instead for client projects. |
| 2 | Deleting a client silently turns its projects into "Myself" projects (`on delete set null`). | DB + `DELETE_CLIENT_DESCRIPTION` | Copy already says so; list the affected projects in the modal. |
| 3 | Create and reorder fire one `UPDATE` per project in parallel. Not atomic; a half-failed reorder leaves mixed `sort_order`. Grows with project count. | `createProject`, `reorderProjects`, `reorderNotes` | One `reorder_projects(ids uuid[])` RPC (owner-applied SQL), or a backend endpoint in one transaction. |
| 4 | `note-images` bucket is **public**. Anyone with a link sees the image, including images in notes about a client. | migration `006` | Private bucket + signed URLs, or accept and document the risk before shipping Phase 4. |
| 5 | Ownership is double-checked in the client (`project?.user_id === userId`). Harmless, but RLS already does it. | `useProjectDetail`, `useProjectNotePage` | Keep as UX guard; no change needed. |

## What can be better (product)

Ordered by value for a freelancer. Each needs a new column, so owner-applied SQL (`007+`).

1. **Project fields:** description, start date, due date, budget / rate, status beyond active (`planning`, `in_progress`, `on_hold`, `done`). Today a project is just a name and a colour.
2. **Progress at a glance:** list rows show open activities, last activity date and note count. Today the list says nothing about health.
3. **Link personal tasks to a project** (`tasks.project_id`). Calendar tasks and projects are separate worlds now.
4. **Client visibility control:** a per-project "shared with client" switch. Today every client project is visible in the portal.
5. **Files on projects** (contracts, assets) in a private bucket, next to reference links.
6. **Search across notes** of a project (title + body), not only the list.
7. **Archive vs delete:** soft delete / restore, so mistakes are recoverable.
8. **Time tracking per project** (the dashboard timer exists but saves nothing to a project).

## Code health

- All files under 120 lines; page → hook → service respected.
- `useProjectsManagement` (113) and `useProjectDetail` (109) are near the limit; adding fields will push them over. Split dialog state from data when you touch them.
- `as unknown as ProjectRow` casts everywhere. Generating Supabase types (`TASKS.md → Later`) removes them.
- No tests. First candidates: `reorderItems`, `mapProject`, `useProjectListFilters`.

## Suggested order

1. Fix #1 and #2 (copy only, no DB).
2. Decide #4 before Phase 4 ships.
3. Owner SQL: project fields + reorder RPC (#3, product 1).
4. List health columns, task ↔ project link, share switch.
