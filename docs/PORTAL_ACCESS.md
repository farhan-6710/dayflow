# Portal access: problems and plan

Status: migrations 007 and 008 and the copy script are written and tested on a throwaway database with a copy of the real data. Nothing is applied to the live database. The web and mobile code is changed and tested against a stand-in with the real migrations, and waits for go-live. Checked on 2026-12-18 against the code, `scripts/migrations/001`–`006` and the live database (read-only).

Goal: one email is one login. That login can use the workspace, the client portal, or both. The database decides access; the frontend only shows it.

## How it works

1. The freelancer opens the client's page and turns on **Portal access**. It is off for new clients and needs an email.
2. The app asks once more, with the address: "Give ana@coffee.com access to this client's projects?" Access starts only after "Give access".
3. The client signs in with that email. The first visit to the portal, or to the workspace (its menu checks too), links every client row that is active, has the switch on and has the same **confirmed** email.
4. After that only the user id counts. Switch off: access ends at once. Email changed by the freelancer: the old login is disconnected and the switch turns off, so the new address is confirmed again in step 2.

A client of several freelancers sees one project list, with the freelancer's name on each project. Nothing to pick or switch.

### Two confirmations, two different mistakes

| Confirmation | Who does it | What it stops |
|---|---|---|
| Question in the app when access is turned on | The freelancer | A mistyped email |
| Confirmation email from Supabase | The person signing up | Someone using an email that is not theirs |

When the confirmation email is needed:
- **Sign-up with email and password:** always. No portal access before the link in the email is opened.
- **Changing the login email:** yes, as today. Both inboxes confirm.
- **Google sign-in:** no extra email. Google has already checked the address.

Supabase sends it only when someone signs up. Turning on Portal access sends no email, so the owner of a mistyped address hears nothing from the app.

## Problems and fixes

| # | Problem today | Fix |
|---|---|---|
| 1 | Typing a contact email gives its owner access, without the freelancer choosing to | The Portal access switch, with a question that shows the address |
| 2 | A login can be linked to one client row only, and projects of two freelancers are mixed under one company name. One live client email is already used by two freelancers | Remove the unique index; show the freelancer's name on each project |
| 3 | Unlinking does nothing while the email still matches | Access checks the user id and the switch, never the email |
| 4 | Clients can end up in an empty workspace and not find the portal | Link between the portals in the account menu. An empty workspace is harmless |
| 5 | The update rule for activities does not check the new `project_id` | Check project access on the new row too |
| 6 | The dashboard's Activity snapshot also counts projects where the user is the client | Count only activities on projects the user owns |
| 7 | One function can fall back to an email the user can edit | Read only the confirmed email from `auth.users` |
| 8 | A client who changes their login email loses the project list, because the list checks only the email | The list checks the user id |
| 9 | A failed request looks like "not a client" | Show an error with "Try again" |
| 10 | A freelancer can set `auth_user_id` to any user through the API | A trigger ignores it |
| 11 | Inactive projects are hidden, but their activities can be read through the API | The access check also needs an active project |
| 12 | Portal Notifications shows the user's workspace reminders, and nothing ever creates one for clients | Remove that page from the portal |
| 13 | Portal Account shows workspace counts (tasks, projects, reminders) | Leave the counts out in the portal |
| 14 | Through the API, a freelancer can attach a project to another freelancer's client | Access also needs the client to belong to the project's owner |
| 15 | The menu link shows only for linked clients, but linking happens on the first portal visit, so a new client in the workspace never sees it | The workspace menu calls `link_client_portal_user()`, which links and answers true or false |
| 16 | The database has more tables, columns and rules than the app needs | New, smaller `df_` tables; the old ones stay as `old_` |

## Database: new `df_` tables

Three files, run in this order, right after each other:

| File | What it does |
|---|---|
| `scripts/migrations/007_rename_old_tables.sql` | Gives every old table, constraint, index and portal function the prefix `old_`, and closes them to the app. No data changes |
| `scripts/migrations/008_new_tables.sql` | Creates 14 new `df_` tables, their triggers, the two portal functions and the access rules |
| `scripts/db/copy_old_data.sql` | Copies all rows from `old_` to `df_` in one transaction, then shows old and new row counts |

The prefix is `df_` in small letters: Postgres turns `DF_` into `df_` unless the name is quoted everywhere.

**From 007 on, every app version that uses the old names stops working:** the live site, installed desktop apps and installed mobile builds. So the new code is finished first, and deployed right after the copy.

### Old to new

| Old | New | What changed |
|---|---|---|
| `profiles` + `user_settings` | `df_profiles` | One table. The five settings are columns here. No `created_at` or `updated_at` |
| `clients` | `df_clients` | New `portal_enabled`. `email` must be lower-case without spaces around it |
| `client_conversation_messages` | `df_client_messages` | No author columns: only the freelancer writes here |
| `projects` | `df_projects` | Same columns |
| `project_reference_links` | `df_project_links` | No `updated_at` |
| `notes` | `df_notes` | Same columns |
| `note_reference_links` | `df_note_links` | No `updated_at` |
| `tasks` | `df_tasks` | Same columns |
| `todos` | `df_todos` | No `updated_at` |
| `reminders` | `df_reminders` | No `updated_at` |
| `notifications` | `df_notifications` | No `read_at`; `status` already says it |
| `client_activity_tasks`, `_meetings`, `_calls` | `df_activity_tasks`, `_meetings`, `_calls` | No `updated_at` |

### Portal access in the database

- `link_client_portal_user()` returns **true or false** (before: the client row). It connects the user to every active client with the switch on and their confirmed email.
- `fetch_client_portal_projects()` returns `id, name, color_hex, provider_name`. It is the only rule for portal access; the activity policies use it too. Every project it returns is active.
- Clients cannot read `df_clients` or `df_projects` directly. Portal pages get projects only from this function, so portal activity queries must not join `df_projects`.
- The trigger on `df_clients` ignores `auth_user_id` from the app, and clears it and the switch when the email changes or is removed.

The `old_` tables stay until the owner asks to drop them in a later migration.

## Web

**Workspace**
- Client page: a "Portal access" switch in Client Details, the only place that gives access. It is disabled without an email.
  - Turning it on opens `ConfirmationModal` with the address. "Cancel" leaves it off.
  - Turning it off needs no question: it can be turned on again and the same login is connected.
- Client form: no switch. When the email of a client with access changes, a line under the field says that access turns off until it is given again.
- Client page status: "Off", "Waiting for first sign-in" or "Connected". The clients list counts and filters use the same three states.
- `fetchOpenActivityCounts()`: only projects the user owns.

**Client portal**
- `ClientProtectedRoute`: loading, then error with "Try again", then not a client, then the portal.
- Remove `ClientPortalProvider`, its context and `useClientPortal`. No page needs a single client any more.
- Projects come from `fetch_client_portal_projects()`. Activities are loaded by the ids of those projects (no join; the project name comes from the list), so someone who is also a freelancer never sees their own work here.
- Show the freelancer's name in the project list, on the project page and in the project choice of a new activity.
- Dashboard text no longer names one company.
- Remove the Notifications page, its route and its menu item. Leave `AccountStats` out of the portal's Account page.

**Account menu**
- Workspace: "Client portal", only when `link_client_portal_user()` returns true. A workspace visit can therefore link a client too.
- Client portal: "My workspace".

Routes and auth redirect paths do not change.

## How the code is written

Same style as the owner's Cafe Portal. Simple, longer, repeated code is better than a clever abstraction. A beginner must be able to read every file. Full rules: [web RULES](./web/RULES.md).

- **A page reads top to bottom:** `useState`, `useQuery`, `useMutation`, loading, error, values, one `return`. No JSX in variables, no `renderX()` functions, no hook that hides the page.
- **The component that changes data owns its `useMutation`.** The Portal access switch saves itself: on success it invalidates the short query key and toasts, on error it toasts.
- **Repeat before you share.** The portal pages each have their own `useQuery` for the projects. No shared hook, context or wrapper for it.
- **Names say what they hold:** queries after their data (`projects`), mutations end in `Mutation` (`accessMutation`), dialogs by what they do.
- **One component per file**, default export, under 120 lines, split by real responsibility only. Props are few and plain.
- **One plain comment above each step** ("Get the projects shared with this client"). Elsewhere only a reason or a trap.
- `{condition && <X />}` for something or nothing (a true/false condition, never a bare number), `? :` only to choose between two.
- **Loading, empty, error and disabled states are all handled.** A failed request is never shown as "no access".
- Before a new file, hook, prop or type: does this change need it now? If not, leave it out. Delete what the change makes unused.

## Edge cases

| Case | What happens |
|---|---|
| Wrong email typed, switch off | Nobody gets access |
| Wrong email typed, switch on | The question shows the address first. If it is confirmed anyway, the owner of that address can get in, but only by signing in to the portal and confirming the email themselves. Correcting the email or turning the switch off ends it at once |
| Someone signs up with a client's email that is not theirs | They cannot open the confirmation email, so they get no login and no access |
| Client has no account yet | They sign up with that email, open the link in the confirmation email, and the first portal visit links them |
| Confirmation email not received | They check spam or sign in with Google using the same address |
| Client signs in with another email, such as a private Google account | "Not a client" page: ask the freelancer to use that email |
| Second freelancer adds the same client later | Linked on the next portal visit; the projects join the same list |
| Client changes their login email | Nothing changes. For a freelancer who adds them later, the new email counts |
| Freelancer changes the client's email | The old login is disconnected and the switch turns off. After it is turned on again, the new email links on its first visit |
| Freelancer removes the email | The link is cleared and the switch turns off |
| Switch off, then on again | The same login is connected again |
| Client marked inactive | Those projects disappear; other freelancers' projects stay |
| Project marked inactive | It disappears from the portal, as today |
| Access removed while the portal is open | The next page comes back empty, because the database hides the rows. Saving shows the normal error |
| No projects shared yet | "No projects yet", not the "not a client" page |
| Same person is freelancer and client | Both portals work with one login and the data stays apart |
| Freelancer adds their own email as a client | Allowed: they see their own project as a client would |
| Client or freelancer account deleted | The database unlinks or removes the rows |
| Two visits link at the same time | Both set the same user id, so nothing breaks |

Accepted risk: a freelancer can put any email on a client, so a stranger's project can appear in someone's portal. It always shows that freelancer's name.

## Order of work

- [x] 1. Owner: check that **Confirm email** is on in Supabase Auth (seen on 2026-12-18). It must stay on: without it, anyone can sign up with someone else's email and get in.
- [x] 2. Owner: take a backup (2026-12-18, 18:53 IST, see [DATABASE.md](./DATABASE.md#backups)).
- [x] 3. Write 007, 008 and the copy script, and test them on a throwaway database.
- [x] 4. Change the web and mobile code to the `df_` tables and build the portal changes. The live database is untouched until this is finished and checked.
- [ ] 4a. With the owner's clear yes: run 007, 008 and the copy, verify, and deploy the new web version right after. Then new desktop and mobile builds.
- [ ] 5. Test with four logins: freelancer only, client of one, client of two, and both roles. Also: sign up without opening the confirmation email, and change the email of a client with access. Try directly through the API: reading another client's project, moving an activity into it, setting `auth_user_id`. All must fail or return nothing.
- [ ] 6. Update DATABASE, SECURITY, PRD, web ARCHITECTURE, TASKS and MEMORY, then delete this file.

## Left out on purpose

- Invite links: they need a token, an expiry, an accept page and a saved token during sign-in. A link sent to the wrong person or forwarded has a similar risk to a mistyped email. Add them when the app can send email.
- Provider picker and provider in the URL: one list with names is enough.
- `has_workspace` flag and a start page: they only hide an empty workspace.
- Roles or memberships table: add it when a workspace can have team members.
- Mobile client portal: it uses sample data. It follows these rules when it connects.
