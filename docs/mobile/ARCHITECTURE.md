# Architecture — DayFlow (mobile)

A Flutter app for iOS and Android. Sign-in, Daily Reminders, the Tasks calendar and dashboard todos use the shared Supabase project; every other screen still works on in-memory dummy data and moves to Supabase one phase at a time. Reminders: [REMINDERS.md](./REMINDERS.md). What to build: [DESIGN.md](./DESIGN.md). Shared product and data: [PRD](../PRD.md).

## Stack

Flutter `>=3.47` (built and tested on 3.50), Dart SDK `^3.13.7`, Material 3. Dependencies:

| Package | Why |
|---------|-----|
| `material_ui` | Flutter's official Material library. It moved out of the SDK in Flutter 3.47, and `package:flutter/material.dart` is deprecated. Import `package:material_ui/material_ui.dart`. |
| `url_launcher` | Opens reference links, websites and email addresses outside the app (http, https and mailto only, through `utils/safe_link.dart`). |
| `flutter_markdown_plus` | Renders a note's Markdown in its Preview tab. It still uses the SDK's old Material types, so it can't read our `material_ui` theme: `note_markdown_style.dart` sets every style from our tokens. |
| `supabase_flutter` | Auth (email, Google through the browser and `dayflow://auth/callback`) and data. It saves the session and handles the deep link itself. |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | Reminder alerts the phone fires on its own at local time ([REMINDERS.md](./REMINDERS.md)). |
| `flutter_lints` (dev) | Analysis, plus `always_use_package_imports` in `analysis_options.yaml` |

Local state uses `StatefulWidget` and `setState`. Animation uses Flutter's built-in implicit widgets. The chart is a `CustomPainter`. Fonts (Ovo, Young Serif) are bundled. Icons come from Material's outlined set. Supabase values come from `--dart-define-from-file=env.json` (copy `env.example.json`; `env.json` is git-ignored): only `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`, the same public values as web. Run with `flutter run --dart-define-from-file=env.json`. Add a package only under the rule in [DESIGN.md](./DESIGN.md#dependencies).

## Folders

```text
apps/mobile/
  images/            brand (logo marks), illustrations, the reference image
  fonts/             Ovo, Young Serif
  lib/
    main.dart
    app/             DayFlowApp (portal and tab state), AppRouter (named routes),
                     TabShell with AppShell and ClientPortalShell, destinations,
                     bottom bar, drawer, FadingPage
    theme/           app_colors (the only hex values), AppPalette, text styles,
                     dimensions, AppTheme
    constants/       app_routes, app_assets, demo_account, demo_client, more_menu,
                     brand_manifest.dart (generated)
      dummy_data/    dummy projects, clients, links, notes, tasks, todos, reminders,
                     client activities, messages, notifications
    models/          immutable data classes (Project, Client, Note, ClientActivity, ...)
    data/            ListStore, AppData and AccountState (in-memory), AppDataScope
    utils/           date and time text, safe links, time ago
    widgets/         widgets used by more than one feature (PageScaffold, AppCard, ...)
    features/<name>/ <name>_screen.dart plus that feature's widgets, flat
  test/              helpers, smoke tests, interaction tests, data tests
```

Features are `auth`, `dashboard`, `tasks`, `projects` (with project detail and notes), `clients` (with client detail and Conversation), `client_activities`, `reminders`, `notifications`, `analytics`, `account`, `settings`, `client_portal` and `more`. Features never import each other, except `client_activities`, which the project, client and portal pages share (as on web). Each feature folder is flat: the screen and its pieces sit side by side. Add a subfolder only when a feature grows well beyond a handful of files.

A widget moves to `widgets/` only once a second feature uses it. Code used by only one widget stays in that file as a private class.

## Layers

| Layer | Where | Does |
|-------|-------|------|
| UI | `features/`, `widgets/`, `app/` | Builds widgets, forms and local UI state (filter, search text, selected day) |
| Logic | plain Dart files in a feature (`dashboard_stats`, `completion_data`, `task_queries`, `reminder_schedule`, `activity_meta`, `analytics_stats`, `portal_scope`) and model methods (`StatusFilter.matches`, `withStatus`) | Rules and counts the UI asks for. No widgets, so unit tested |
| Data | `models/`, `data/`, `constants/dummy_data/` | Immutable models, the in-memory stores and the dummy values |

## Dummy data and stores

Dummy data lives in `lib/constants/dummy_data/`, like the web app's constants: `DummyProjects`, `DummyClients`, `DummyLinks`, `DummyTodos` and `DummyReminders` are fixed lists; `DummyNotes`, `DummyActivities`, `DummyMessages` and `DummyNotifications` are dated around today. `DummyTasks.build(now)` makes tasks from three months back to the end of next month, like the web's `seed:present-month-tasks` (fixed random seed; past tasks ~88% done, the rest missed or in progress; future tasks to do).

`DayFlowApp` creates one `AppData` and provides it with `AppDataScope` above `MaterialApp`, so sheets and dialogs can reach it. `AppData` holds one `ListStore<T>` per list (a `ValueNotifier` with `add`, `update`, `remove`, `move`). Every change replaces the list with a new unmodifiable one. Widgets listen with `ValueListenableBuilder` (or `ListenableBuilder` for the dashboard, which follows tasks and projects). Counts such as Total, Active, Pending and the chart are always derived from the lists, never stored. Everything resets when the app restarts.

`AppData` also cascades deletes as on web: a project takes its notes, links and activities with it; a client takes their Conversation, and their projects become personal. `AccountState` holds the profile (Sign in checks its email and password; Settings can change them) and the settings (theme, page transitions, notification switches).

Each add or edit opens `showFormSheet` with a form (`ProjectForm`, `ClientForm`, `TaskForm`, `ReminderForm`, `TodoForm`, `LinkForm`, `ActivityForm`). The form is built on `SheetForm`, which checks every field, toasts if one is wrong, and returns the new item. The screen or row then writes it to the store and toasts. Deletes confirm first through `AppRowMenu`.

## Navigation

There is no router package. Each portal is a `TabShell`: one selected destination (a `ValueNotifier` owned by `DayFlowApp`), every page mounted in a `Stack` and faded with `FadingPage`, so pages keep their filters, search and selected day. The workspace (`AppShell`, `AppDestination`) has five tabs plus Daily Reminders in the drawer; the client portal (`ClientPortalShell`, `PortalDestination`) has Home, Projects, Alerts and More.

Pages opened on top (project, note, client, notifications, analytics, account, settings, portal project) use named routes: names in `constants/app_routes.dart` (like the web's route constants), screens built by `AppRouter` in `app/`. Features call `Navigator.pushNamed`, so they never import each other. Shared names build the page of the portal that is showing (Analytics, Account). Account's quick links switch the shell's tab through the same notifier. Revisit `go_router` only with deep links (see below).

The client portal opens from More → Client Portal as the dummy client Eat Rite (`DemoClient`). `PortalScope` limits it to that client's projects and their activities, like the portal RPCs; the client can raise activities and edit only the ones they raised.

## State and data flow

`DayFlowApp` holds which portal shows (none means Sign in) and each portal's tab. Everything else lives in `AppData` (above); the app's theme follows `AccountState.settings`. There is no provider or state package. Nothing is persisted.

## Theme

`AppTheme` builds the light and dark `ThemeData` from one `AppPalette` each. The palette is a `ThemeExtension`, and widgets read it through `context.palette`. Shared component looks live in the theme: the filled and outlined button shape, plus the input fill and borders. Widgets set only what differs, such as a size or colour. Text styles are in `AppTextStyles`; spacing, radii, sizes and the card shadow are in `app_dimensions.dart`.

## Tokens and brand

Colours come from `shared/brand/theme.json`. For this milestone they are copied once into `theme/app_colors.dart`, and nowhere else. A later step can generate that file from the JSON, as the web does for CSS.

Brand copy comes from `lib/constants/brand_manifest.dart`. `bun run brand:generate` in `apps/web` generates it from the root `brandManifest.json`. Flutter cannot import JSON from outside its package, so the generated file is the bridge. Do not edit it by hand. It starts with `// dart format off`, so `dart format .` leaves it alone and `bun run build`'s staleness check keeps passing.

## Deploy

Not released. Bundle id is `com.dayflow.dayflow` for now (see [MEMORY.md](./MEMORY.md)).

## Services and Supabase

`lib/services/` holds every outside call: `supabase_setup.dart` (starts the client), `auth_service.dart`, `reminder_service.dart` (with `reminder_mapping.dart`), `task_service.dart` and `todo_service.dart` (with `work_item_mapping.dart`), `db.dart` (table and column names) and `reminder_alerts.dart` (local notifications). `AppServices` bundles them; `DayFlowApp(services: ...)` takes fakes in tests.

`DayFlowApp` listens to the Supabase session: a session (saved or new) opens the workspace and loads reminders; none shows Sign in and cancels every alert. Coming back to the front reloads reminders. `AppData.reminders`, `.tasks` and `.todos` are `ReminderData`, `TaskData` and `TodoData` (list, loading, error): each save goes to Supabase first and the list changes once it worked (reminders then reschedule their alerts). `AppData.loadAll()` and `clearAll()` run on sign-in, resume and sign-out. Screens save through `<feature>_actions.dart` and `widgets/save_with_toast.dart`, which toasts the result. Other stores move the same way, one phase at a time, so screens keep their widgets.

Google, sign-up and email-change links send the browser to the live site's `/auth/desktop-oauth-bridge` (allow-listed, also used by desktop), which forwards the `code` to `dayflow://auth/callback` (Android intent filter, iOS URL scheme); supabase_flutter then finishes the sign-in. Supabase does not redirect to `dayflow://` itself; Forgot password opens the web form, so the whole reset stays in one browser. Sign-out is `scope: local`, as on web. No state, router or model packages were needed.
