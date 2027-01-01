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
  features/    one folder per area, with its screens, forms and widgets
    tasks/     the task form, row and menu, which several features show
    menu/      the menu that slides in, for the workspace and the client portal
  widgets/     widgets that several features use
    page/ cards/ tabs/ forms/ menus/ toast/
  data/        Query (our useQuery), AppData (the queries several screens share),
               and what stays on the phone: the login, the side and the theme
  services/    the API calls, one function per endpoint, and the phone's alerts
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
| Skeleton and `ErrorBanner` | `LoadView(queries: …, builder: …)`, which shows our `ErrorBanner` |
| `useMutation` with a toast | `saveWithToast(…)`, or `SheetForm` in a form |
| `lib/axios.js`, `lib/session.js` | `services/api_client.dart`, `data/session_store.dart` |

## From a tap to the database

Example: the user adds a task.

1. `TaskForm` calls `createTask` in `task_service.dart`.
2. `api.post` adds the login token and sends `POST /tasks`.
3. If it worked, the form calls `AppData.loadTasks()`, which loads every task list again, also those of open pages. Then it shows a toast and closes.
4. If it failed, the form stays open with what was typed and the server's message.

## How it works
- The app starts with an opening animation (`OpeningAnimation`). Android shows only the page colour before it, set by `LaunchTheme` in `values`, `values-night`, `values-v31` and `values-night-v31`. Without one of them Android picks its own colour, and the start flashes.
- Raise the build number in `pubspec.yaml` for every build you give out: some phones (vivo) keep the app's old notification icon until it changes.
- The Android icon (`mipmap-anydpi-v26/ic_launcher.xml`, from `bun run icons:generate`) follows the phone's dark mode, not the app's theme: Android cannot change an icon from inside the app.
- The start follows the theme picked in the app: `ThemeStore` tells Android the choice (`MainActivity.kt`, Android 12+). Older Android shows the phone's theme until the first frame.
- Known, and not ours to fix: when the app's theme differs from the phone's, a start from vivo's home screen flashes the icon's colour for about 0.2 s.
- `portal` (`portal_store.dart`) says which side opens: the workspace or the client portal. It is chosen on the sign-in screen or in the menu, and kept on the phone.
- `PortalAccessCheck` opens the client portal only for someone's client. It asks `POST /portal-access` on sign-in and each time the app comes back. No access shows `NotAClient`, a failed check shows "Try again".
- `AppPortal` says who uses the tasks, meetings and chat. A client changes only what they raised.
- Data of several screens is in `AppData`. It loads on sign-in and when the app comes back to the front. Data of one page, such as a project's notes, is a `Query` in that page.
- `AppData.homeTasks` holds only the tasks that Home and the menu show, with their counts. A page with its own task list adds its `Query` to `AppData.taskQueries` and removes it when it closes.
- `api` renews the login token and turns a failure into an error with the server's message. A `401` signs out. No connection never does.
- The app follows `api.session`. When it ends, the pages on top close and Sign in shows. The login is in the phone's secure storage (`session_store.dart`).
- Google and email links come back through a [web page](../web/ARCHITECTURE.md#login-addresses) to `dayflow://auth/callback`. Forgot password opens the web form.
- Join opens an online meeting's Google Meet link in the Meet app or the browser. While the server makes a link, the form's toast says so (`meetLinkWait`).

## Flowy

It works [as on web](../web/ARCHITECTURE.md#assistant). The answer arrives as JSON lines (`assistant_service.dart`), and is always read to the end. When Gemini names a tool, the phone runs it with the user's own login (`features/assistant/tools/assistant_tools.dart`) and asks again (`assistant_answer.dart`), at most six rounds. The server searches the tasks and notes, so the phone never loads them all.

- Flowy writes web links. `openAssistantLink` opens the app's own page for them, and pages only the web has in the browser.
- The chat (`AssistantChat` in `AppData`) lasts until sign-out or New chat. Only the workspace has Flowy (`WorkspaceTabs`).

## Reminder alerts

The phone schedules its own alerts (`flutter_local_notifications`), so they work offline and with the app closed.

- Every load of the reminders schedules them again: on sign-in, when the app opens, every minute while it is open, and after each change. Signing out or deleting the account cancels them.
- A reminder repeats on weekdays, or rings once on its date (`remind_on`). One that has rung stays in the list as "Passed", so it can get a new date or be deleted.
- A reminder changed on another phone reaches a closed phone only when the app opens next. A push message (Firebase) would solve that.
- Alerts are alarm clocks (`AndroidScheduleMode.alarmClock`), because battery savers delay ordinary exact alerts by minutes. The status bar shows an alarm icon while one waits.
- An alert is lost only if the user sets the app's battery use to "Restricted" or force stops it (App info). The app cannot change that.
- A new alert sound needs a new channel id, because Android keeps the old one.
- iOS keeps at most 64 alerts.

Android permissions that need attention. The others are given at install:

| Permission | For | How it is given |
|------------|-----|-----------------|
| `POST_NOTIFICATIONS` | Showing the alert | Android 13+ asks when the reminders first load after sign-in |
| `USE_EXACT_ALARM` | Ringing on the minute (Android 13+) | At install. Google Play allows it only for alarm and calendar apps, so the store page must say so |
| `SCHEDULE_EXACT_ALARM` | The same, on Android 12 only | On by default. If the user turns it off in "Alarms & reminders", alerts can come late |

## Good to know
- `flutter_markdown_plus` cannot see our theme, so `note_markdown_style.dart` sets every style.
- `PUT` replaces the whole row, so models also carry values the app does not show, such as a task's priority. A status change uses `PATCH`.
- My Calendar (`features/my_calendar/`) shows the tasks with the client tasks and meetings of the user's projects. `getCalendarMonth` loads the weeks of one month, and the selected day when that is in another month.
- The mobile app has no client pages. The clients are in `AppData` for My Calendar's filter (`CalendarClientFilter`) and the project form.
- `compileSdk` stays at 37: the notifications package needs it. `timezone` loads `latest_all.dart`, because phones report old names such as `Asia/Calcutta`.
- Tests load the real fonts, and use `.hitTestable()` because hidden tabs stay mounted.
