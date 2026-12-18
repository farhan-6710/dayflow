# Tasks — DayFlow (mobile)

`[x]` done · `[ ]` to do. What the UI covers: [DESIGN.md](./DESIGN.md) · Structure: [ARCHITECTURE](./ARCHITECTURE.md).

## Done

- [x] Expo app removed; Flutter app created (`apps/mobile`)
- [x] Phase 1: foundation and design system (theme, text styles, dimensions)
- [x] Phase 2: app shell, bottom navigation, drawer, More
- [x] Phase 3: Dashboard
- [x] Phase 4: Tasks Calendar
- [x] Phase 5: Projects
- [x] Phase 6: Clients
- [x] Phase 7: Daily Reminders
- [x] Phase 8: Sign in and shared overlays
- [x] Phase 9: polish and smoke tests across phone sizes, both themes and large text (`test/app_test.dart`)
- [x] Brand copy read from the generated `brand_manifest.dart` (source: root `brand_manifest.js`)
- [x] Docs moved to `docs/mobile/`; `UI_SPEC.md` renamed to `DESIGN.md`
- [x] Refactor (2026-12-09): flat `lib/` folders (`app`, `theme`, `constants`, `models`, `data`, `utils`, `widgets`, flat `features/<name>/`), `package:` imports, `material_ui`, shared button and input looks in the theme, duplicated pieces merged (`BrandTitle`, `StatusFilter.matches`, `DemoAccount`), files under 120 lines, doc comments, interaction and data tests (27 tests). Every screen was pixel-compared with the previous build in light and dark, and all 22 captures match

- [x] Working dummy data (2026-12-09): dummy data in `lib/constants/dummy_data/`, in-memory `AppData` stores; add, edit and delete (with confirm and toasts) for projects, clients, tasks, reminders and todos; Active / Inactive status on projects and clients; task status (To do, In progress, Completed, Missed) with date and time pickers; todo ticks and drag-to-reorder; reminder repeat days and "Next" time; dashboard metrics, chart (month picker), weekly insights counted from tasks; working time tracker; sign in checks the fields and accepts the demo account; mobile RULES brought in line with web RULES. 43 tests

## Web parity plan (started 2026-12-09)

Every web page on mobile, on dummy data, in four phases. Each phase ends with format, analyze, tests and doc updates.

- [x] Phase 1 — Navigation and detail pages: named routes (`constants/app_routes.dart`, like web's route constants), `DetailScaffold` with back button, `UnderlineTabs`. Projects pick a client (or Personal) like web. Project detail: header menu (Edit, Mark active / inactive, Delete), Overview (Project Details), References (links: add, edit, delete, open). Client detail: header menu (Edit, Delete), Overview (Client Details), Projects (client's projects, add one for this client). Clients gain mobile, secondary contact and number, website. `url_launcher` opens links (http, https, mailto only)
- [x] Phase 2 — Notes, client activities, conversation: project Notes tab (list, reorder, delete) and the note screen (title, category, Markdown source and Preview with `flutter_markdown_plus`, unsaved-changes guard, duplicate, delete). Client activities (tasks, meetings, calls) on project and client pages: kind tabs, status, add, edit, delete, mark complete, summary stats. Client Conversation (send, edit, delete). Dashboard Activity snapshot counted from activities
- [x] Phase 3 — Account pages: Notifications (Reminders and Tasks, mark read; from the bell and More), Analytics (task stats, tasks by status, notes per project), Account (profile summary and edit, stats, quick links), Settings (notification toggles, appearance and page transitions, email, password). Theme and profile move into `AppData`; sign in checks the in-memory account
- [x] Phase 4 — Client portal: More → Client Portal opens the portal as a dummy client. Tabs Home, Projects, Notifications, More. Client dashboard, shared projects, project detail with activities the client can raise (only their own stay editable), client notifications, client analytics, account and settings. Workspace Portal switches back

Done 2026-12-09: 71 tests (unit, interaction, and a 310-wide dark, large-text sweep of every page on top). Not on mobile: the Flowy assistant (it runs in the Express server, so mobile would have to call it), the public website (web marketing pages), note image uploads and profile pictures (need Storage and the network).

## Supabase and reminders (started 2026-12-09)

Plan and reasons: [REMINDERS.md](./REMINDERS.md).

- [x] Phase 1: Supabase client (`env.json`), sign in with email, demo and Google (browser, `dayflow://auth/callback`), create account, forgot password (opens the web form), Settings password and email through Supabase Auth, sign out (`scope: local`)
- [x] Phase 2: Daily Reminders read and write the `reminders` table, with "Turn off for now" and "Off until" as on web; pull to refresh; loading, empty and error states
- [x] Phase 3: local alerts with `flutter_local_notifications`, rescheduled on start, resume and every change; cancelled on sign-out; exact alarms through `USE_EXACT_ALARM` (hint only on Android 12); unchanged syncs leave alarms alone
- [x] Alert fix (2026-12-17): phones that report an old time zone name (`Asia/Calcutta`) scheduled no alerts at all. `LocalZone` loads the full zone data (`latest_all.dart`) and falls back to UTC for an unknown name. Owner confirmed alerts on their phone with the app in the background and closed
- [x] Reminder sound (2026-12-17): the Expo app's `notification_sound.wav` (from `54903a4`) restored to `android/app/src/main/res/raw/` and `ios/Runner/` (added to the Xcode project). Android uses the new channel `reminders_sound` and deletes the old `reminders` channel. iOS not tested (no Xcode on the Mac)
- [ ] Phase 4 (needs the owner): FCM change push so web edits reach a closed phone. Firebase project, a service-account secret, and approving a new migration (`009` or later) (`push_tokens` + webhook)
- [x] Tasks and todos on Supabase (2026-12-09): Tasks calendar and dashboard todos read and write `tasks` and `todos` as web does (new tasks top of their day, new todos first, drag order saved as `sort_order`); dashboard, Account and Analytics counts come from the real tasks; loading, error and pull-to-refresh on the calendar
- [ ] Next screens on Supabase, one at a time: projects and notes, clients and Conversation, client activities, notifications, settings and profile, client portal (portal RPCs), then dashboard and analytics from the loaded lists

## Needs the owner

- [ ] Review every screen against the reference image. Dashboard numbers now come from the dummy tasks, so they no longer match the image's 14 / 604
- [ ] Try the new pages on a phone: project and client pages, notes, activities, Conversation, account pages and the client portal (More → Client Portal)
- [ ] Replace `images/illustrations/hero-plant-cup.png` (cut from the reference, so soft) with final art
- [ ] Android tools: `flutter doctor` reported cmdline-tools missing and licenses not accepted, so Android has not been built. Build and check on Android and real devices
- [ ] Decide the open items in [MEMORY.md](./MEMORY.md) (app id, reminder Done / Missed, push tokens) before the database is connected

## Later

- [ ] Generate `app_colors.dart` from `shared/brand/theme.json`. Then decide whether to stop generating `shared/brand/theme.ts`, an Expo-era file nothing imports
- [ ] Move remaining UI strings into the manifest only if they are brand copy (name, tagline, portal labels already are). The demo account is in `lib/constants/demo_account.dart`, as on web
- [ ] On hold, needs a server or a database change: push between client and owner when an activity is raised or changed; updating a phone's reminders while the app is closed
