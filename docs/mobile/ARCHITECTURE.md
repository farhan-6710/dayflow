# Architecture (mobile)

```text
screen → Query → service function → api ─► Express server ─► Supabase
```

The same API as web ([list](../web/ARCHITECTURE.md#api)).

## Where things are

```text
apps/mobile/lib/
  main.dart    reads the saved sign-in, then starts the app
  app/         Sign in or the app, and the bottom bar
  features/    one folder per area, with its screens and widgets
  widgets/     widgets that several features use
  data/        Query (our useQuery) and AppData (the queries several screens share)
  services/    the API calls, one function per endpoint
  models/      data classes with fromJson and toJson
  theme/ constants/ utils/
apps/mobile/test/   tests, with a server in memory (fake_server.dart)
```

## If you know the web app

| Web | Mobile |
|-----|--------|
| `useQuery` | `Query(getTasks)`: `data`, `error`, `load()` |
| `invalidateQueries` | `query.load()` after a save |
| `setQueryData` | `query.setData(…)` |
| Skeleton and `ErrorBanner` | `LoadView(queries: …, builder: …)` |
| `useMutation` with a toast | `saveWithToast(…)`, or `SheetForm` in a form |
| `lib/axios.js`, `lib/session.js` | `api_client.dart`, `session_store.dart` |

## From a tap to the database

Example: the user adds a task.

1. `TaskForm` calls `createTask` in `task_service.dart`.
2. `api.post` adds the login token and sends `POST /tasks`.
3. If it worked, the form loads `AppData.tasks` again, shows a toast and closes. Every screen that shows tasks rebuilds.
4. If it failed, the form stays open with what was typed and the server's message.

## How it works
- The app starts with an opening animation (`AppOpener`). Android shows only the page colour before it.
- The Android home-screen icon (`mipmap-anydpi-v26/ic_launcher.xml`) is the logo on the page colour (in dark mode on `muted`), made by `bun run icons:generate` like every other icon. It follows the phone's dark mode (`mipmap-night-*`, `values-night`), not the theme picked in the app: Android has no safe way to change an icon from inside the app. A one-colour layer serves Android 13+ themed icons. Some launchers grow the icon's colour into the window on launch, so a start from the home screen can flash once when the app's theme differs from the phone's; with System it never does.
- `portal` (`portal_store.dart`) says which side opens: the workspace or the client portal. It is chosen on the sign-in screen or in the menu, and kept on the phone.
- `PortalGate` opens the client portal only for someone's client. It asks `POST /portal/link` on sign-in and each time the app comes back. No access shows `NotAClient`, a failed check shows "Try again".
- `ActivitySide` says who uses the tasks, meetings and chat. A client changes only what they raised.
- Data of several screens is in `AppData`. It loads on sign-in and when the app comes back to the front. Data of one page, such as a project's notes, is a `Query` in that page.
- `api` renews the login token and turns a failure into an error with the server's message. A `401` signs out. No connection never does.
- The app follows `api.session`. When it ends, the pages on top close and Sign in shows.
- Google and email links come back through the web page `/auth/desktop-oauth-bridge` to `dayflow://auth/callback`. Forgot password opens the web form.
- Video calls open `WEB_URL/meet/<id>` in the browser.

## Flowy

The assistant works as on web, through the same `POST /assistant`. The answer arrives as JSON lines (`assistant_service.dart`), and is always read to the end. When Gemini names a tool, the phone runs it with the user's own login (`features/assistant/assistant_tools.dart`) and asks again (`assistant_loop.dart`), at most six rounds. Tool names match `server/assistant/tools.js`.

- Flowy writes web links. `openAssistantLink` opens the app's own page for them, and pages only the web has in the browser.
- The chat (`AssistantChat` in `AppData`) lasts until sign-out or New chat. Only the workspace has Flowy (`ShellTabs`).

## Reminder alerts

The phone schedules its own alerts (`flutter_local_notifications`), so they work offline and with the app closed.

- Every load of the reminders schedules them again: on sign-in, when the app opens, every minute while it is open, and after each change. Signing out cancels them.
- A reminder repeats on weekdays, or rings once on its date (`remind_on`). One that has rung stays in the list as "Passed", so it can get a new date or be deleted.
- A reminder changed on another phone reaches a closed phone only when the app opens next. A push message (Firebase) would solve that.
- Alerts are set as alarm clocks (`AndroidScheduleMode.alarmClock`, Android's `setAlarmClock`), as alarm apps do. Doze and phone makers' battery savers hold back ordinary exact alerts for minutes, but not these. The status bar shows an alarm icon while one waits.
- `USE_EXACT_ALARM` allows them on Android 13+ at install. Google Play allows it only for apps about alarms or calendars, so the store page must say so. Without the permission (Android 12 turned off), alerts are inexact and can come late.
- An alert can still be lost only if the user restricts the app's battery use or force stops it (App info). The app cannot change that setting for the user.
- A new alert sound needs a new channel id, because Android keeps the old one.
- iOS keeps at most 64 alerts.

## Good to know
- Material comes from the `material_ui` package. `flutter/material.dart` is deprecated.
- `flutter_markdown_plus` cannot see our theme, so `note_markdown_style.dart` sets every style.
- `PUT` replaces the whole row, so models also carry values the app does not show, such as a task's priority. A status change uses `PATCH`.
- A task can be for a client (`client_id`), chosen in `TaskForm`. The mobile app has no client pages, so the filter on Tasks (`TaskClientFilter`) shows one client's tasks. The clients are in `AppData`, for the task and project forms.
- `compileSdk` stays at 37: the notifications package needs it. `timezone` loads `latest_all.dart`, because phones report old names such as `Asia/Calcutta`.
- Tests load the real fonts, and use `.hitTestable()` because hidden tabs stay mounted.
