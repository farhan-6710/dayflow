# Architecture — DayFlow (mobile)

A Flutter app for iOS and Android. Everything it shows comes from the same Express API as the web app. It never talks to Supabase. The API itself: [web ARCHITECTURE](../web/ARCHITECTURE.md#api). Reminders: [REMINDERS.md](./REMINDERS.md). Look: [DESIGN.md](./DESIGN.md).

```text
screen → <feature>_actions / widget → AppData list → service → ApiClient ─► Express (:4000) ─► Supabase
chat screen → ChatData → ChatService ─► Express, with live messages over Socket.IO
```

## Stack

Flutter `>=3.47` (built and tested on 3.50), Dart SDK `^3.13.7`, Material 3. Dependencies:

| Package | Why |
|---------|-----|
| `material_ui` | Flutter's official Material library. It moved out of the SDK in Flutter 3.47, and `package:flutter/material.dart` is deprecated. Import `package:material_ui/material_ui.dart` |
| `http` | Every request to the API |
| `socket_io_client` | New chat messages the moment they are sent |
| `shared_preferences` | Keeps the login on the phone |
| `app_links` | Brings Google sign-in and email links (`dayflow://auth/callback`) back to the app |
| `url_launcher` | Opens links, websites, email addresses and video meetings outside the app |
| `flutter_markdown_plus` | Renders a note's Markdown in its Preview tab. It still uses the SDK's old Material types, so `note_markdown_style.dart` sets every style from our tokens |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | Reminder alerts the phone fires on its own at local time ([REMINDERS.md](./REMINDERS.md)) |
| `flutter_lints` (dev) | Analysis, plus `always_use_package_imports` in `analysis_options.yaml` |

State uses `setState` and `ValueNotifier`, animation the built-in implicit widgets, and the chart a `CustomPainter`. Add a package only under the rule in [DESIGN.md](./DESIGN.md#dependencies).

## Addresses

`env.json` (copy `env.example.json`; git-ignored) goes in through `--dart-define-from-file=env.json`. `constants/app_urls.dart` reads it.

| Name | Is |
|------|----|
| `API_URL` | The Express API. From the Android emulator your computer is `http://10.0.2.2:4000`. From a real phone it is your computer's address on the Wi-Fi, such as `http://192.168.1.20:4000`. A release build needs an `https` address |
| `WEB_URL` | The web app, for the video call page. Without it: the live site |

## Folders

```text
apps/mobile/
  images/            brand (logo marks), illustrations, the reference image
  fonts/             Ovo, Young Serif
  lib/
    main.dart
    app/             DayFlowApp (who is signed in, portal and tab), AppRouter (named routes),
                     TabShell with AppShell and ClientPortalShell, bottom bar, drawer
    theme/           app_colors (the only theme colours), AppPalette, text styles, dimensions
    constants/       app_urls, app_routes, app_assets, project_colors, demo_account, more_menu,
                     brand_manifest.dart (generated)
    models/          immutable data classes (Project, Client, Note, ClientActivity, ...)
    services/        everything outside the app: ApiClient, SessionStore, one service per API
                     area, reminder_alerts (the phone's notifications)
    data/            AppData and its lists, PortalData, ChatData, AppDataScope
    utils/           date and time text, safe links, time ago
    widgets/         widgets used by more than one feature
    features/<name>/ <name>_screen.dart plus that feature's widgets, flat
  test/              tests, the in-memory server (fake_server.dart) and its sample data (dummy_data/)
```

Features never import each other, except `client_activities`, which the project, client and portal pages share (as on web). A widget moves to `widgets/` only once a second feature uses it.

## Requests and login

- `ApiClient` sends every request. It adds the login token, renews it one minute before it runs out (requests at the same moment share one renewal), and turns a failure into an `ApiException` with the server's own message. A `401`, or a refused renewal, signs out. No connection never does.
- `SessionStore` keeps the tokens and the user on the phone, as the web app keeps them in the browser.
- `AuthService` calls `/auth`. Its `changes` stream drives the app: an account opens the workspace and loads everything; none shows Sign in, empties every list and cancels the alerts.
- Google, sign-up and email-change links send the browser to the live site's `/auth/desktop-oauth-bridge` (allow-listed, also used by desktop). It forwards the `code` to `dayflow://auth/callback` (Android intent filter, iOS URL scheme), and `AuthService` trades it at `/auth/exchange`. Flutter's own deep links are off, so it does not open the link as a page.
- Forgot password opens the web form, so the whole reset stays in one browser.

## Data

`DayFlowApp` creates one `AppData` and provides it with `AppDataScope` above `MaterialApp`, so sheets and dialogs reach it.

| Class | Holds |
|-------|-------|
| `ServerList<T>` | One list from the server, with `loading` and `error`. `create`, `save` and `delete` go to the server first; the list changes only once they worked, and a failure throws |
| `OrderedList<T>` | A `ServerList` you can drag into order: todos and notes |
| `ReminderData` | The reminders. Every load and change also schedules the phone's alerts again |
| `PortalData` | What freelancers share with the signed-in client, and whether the user is a client at all |
| `ChatData` | One open chat. It lives as long as the Chat tab shows |
| `AccountState` | Profile and settings. The theme stays on the phone |

- Tasks, todos, reminders, projects, clients, notes and notifications load on sign-in and each time the app comes back to the front. Links, activities and private notes load when their page opens. Every page can be pulled down to load again.
- Screens save through `<feature>_actions.dart` and `saveWithToast`, which toasts the result or the reason it failed. Deleting a project or client also drops what belonged to it (`app_data_relations.dart`), as the server does.
- Counts are always derived from the lists, never stored.
- Rows become models in the service of that area, or in a `*_mapping.dart` beside it when there is more to convert.
- The server replaces whole rows on `PUT`, so a model carries what the app does not show: a task's description and priority, and a longer meeting's end date.

## Navigation

There is no router package. Each portal is a `TabShell`: every tab stays mounted in a `Stack` and fades, so it keeps its filters and search. The workspace has Home, Tasks, Projects, Clients and More, plus Daily Reminders in the drawer. The client portal (More → Client Portal) has Home, Projects and More. `PortalGate` shows its pages, or says that this account is no client.

Pages on top use named routes: names in `constants/app_routes.dart`, screens in `AppRouter`. Features call `Navigator.pushNamed`, so they never import each other.

## Theme and brand

`AppTheme` builds light and dark from one `AppPalette` each; widgets read it through `context.palette`. Colours are copied from `shared/brand/theme.json` into `theme/app_colors.dart`. A project's `color_hex` is a key, as on web: `constants/project_colors.dart` maps the presets to their theme shades.

Brand copy comes from `lib/constants/brand_manifest.dart`, generated from the root `brand_manifest.js` by `bun run brand:generate` in `apps/web/client`. Do not edit it by hand.

## Tests

Widget tests run the app's real services against `test/fake_server.dart`, the API in memory, through `http`'s `MockClient`. Only the phone's alerts and the live chat connection are replaced (`fake_services.dart`).

## Deploy

Not released. A release needs the hosted server's address in `API_URL`. Bundle id is `com.dayflow.dayflow` for now (see [MEMORY.md](./MEMORY.md)).
