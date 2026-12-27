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
- The app starts with an opening animation (`OpeningAnimation`). Android shows only the page colour before it: `LaunchTheme` in `values`, `values-night`, and on Android 12+ `values-v31` and `values-night-v31`, which also set the start screen's colour. Without one of them Android picks a colour from its own theme or the icon, and the start flashes.
- Raise the build number in `pubspec.yaml` for every build you give out: some phones (vivo) keep the app's old notification icon until it changes.
- The Android icon (`mipmap-anydpi-v26/ic_launcher.xml`, from `bun run icons:generate`) follows the phone's dark mode, not the app's theme: Android cannot change an icon from inside the app.
- The start follows the theme picked in the app, not the phone's: `ThemeStore` tells Android the choice over the `dayflow/theme` channel (`MainActivity.kt`, `setApplicationNightMode`, Android 12+), and Android keeps it for the next start. Older Android shows the phone's theme until the first frame.
- Known, and not ours to fix: started from the home-screen icon, vivo's launcher grows the icon (in the phone's theme) into the window before the app's start screen shows. So when the app's theme differs from the phone's, that start flashes the icon's colour for about 0.2 s. Started any other way (tested with a direct start), or with System picked, it does not.
- `portal` (`portal_store.dart`) says which side opens: the workspace or the client portal. It is chosen on the sign-in screen or in the menu, and kept on the phone.
- `PortalGate` opens the client portal only for someone's client. It asks `POST /portal-access` on sign-in and each time the app comes back. No access shows `NotAClient`, a failed check shows "Try again".
- `ActivitySide` says who uses the tasks, meetings and chat. A client changes only what they raised.
- Data of several screens is in `AppData`. It loads on sign-in and when the app comes back to the front. Data of one page, such as a project's notes, is a `Query` in that page.
- `AppData.homeTasks` holds only the tasks that Home and the menu show, with their counts. A page with its own task list adds its `Query` to `AppData.taskQueries` and removes it when it closes.
- `api` renews the login token and turns a failure into an error with the server's message. A `401` signs out. No connection never does.
- The app follows `api.session`. When it ends, the pages on top close and Sign in shows.
- Google and email links come back through the web page `/auth/desktop-oauth-bridge` to `dayflow://auth/callback`. Forgot password opens the web form.
- Join opens an online meeting's Google Meet link in the Meet app or the browser. While the server makes a link, the form's toast says so (`meetLinkWait`).

## Flowy

The assistant works as on web, through the same `POST /assistant`. The answer arrives as JSON lines (`assistant_service.dart`), and is always read to the end. When Gemini names a tool, the phone runs it with the user's own login (`features/assistant/tools/assistant_tools.dart`) and asks again (`assistant_answer.dart`), at most six rounds. Tool names match `server/assistant/tools.js`. The server searches the tasks and notes, so the phone never loads them all.

- Flowy writes web links. `openAssistantLink` opens the app's own page for them, and pages only the web has in the browser.
- The chat (`AssistantChat` in `AppData`) lasts until sign-out or New chat. Only the workspace has Flowy (`WorkspaceTabs`).

## Reminder alerts

The phone schedules its own alerts (`flutter_local_notifications`), so they work offline and with the app closed.

- Every load of the reminders schedules them again: on sign-in, when the app opens, every minute while it is open, and after each change. Signing out cancels them.
- A reminder repeats on weekdays, or rings once on its date (`remind_on`). One that has rung stays in the list as "Passed", so it can get a new date or be deleted.
- A reminder changed on another phone reaches a closed phone only when the app opens next. A push message (Firebase) would solve that.
- Alerts are alarm clocks (`AndroidScheduleMode.alarmClock`), as in alarm apps. Doze and battery savers delay ordinary exact alerts by minutes, but not these. The status bar shows an alarm icon while one waits.
- An alert is lost only if the user sets the app's battery use to "Restricted" or force stops it (App info). The app cannot change that.
- A new alert sound needs a new channel id, because Android keeps the old one.
- iOS keeps at most 64 alerts.

Android permissions. Only notifications asks the user:

| Permission | For | How it is given |
|------------|-----|-----------------|
| `POST_NOTIFICATIONS` | Showing the alert | Android 13+ asks "Allow notifications?" when the reminders first load after sign-in. Older Android: on, no question |
| `USE_EXACT_ALARM` | Ringing on the minute (Android 13+) | At install, no question, no switch. Google Play allows it only for alarm and calendar apps, so the store page must say so |
| `SCHEDULE_EXACT_ALARM` | The same, on Android 12 only | On by default. If the user turns it off in "Alarms & reminders", alerts can come late |
| `RECEIVE_BOOT_COMPLETED` | Setting the alerts again after a restart | At install, no question |
| `INTERNET` | The server | At install, no question |
| `VIBRATE` | Vibrating with the alert (added by the notifications package) | At install, no question |

## Good to know
- Material comes from the `material_ui` package. `flutter/material.dart` is deprecated.
- `flutter_markdown_plus` cannot see our theme, so `note_markdown_style.dart` sets every style.
- `PUT` replaces the whole row, so models also carry values the app does not show, such as a task's priority. A status change uses `PATCH`.
- My Calendar (`features/my_calendar/`) shows the tasks with the client tasks and meetings of the user's projects. `getCalendarMonth` loads the weeks of one month, and the selected day when that is in another month. They can be changed in the day's list.
- A task is personal or on a project (`project_id`), chosen in `TaskForm`. A project's Overview lists its tasks (`ProjectTasks`), and the portal shows a shared project's tasks to read. The mobile app has no client pages, so My Calendar's filter (`CalendarClientFilter`) shows one client's work. The clients are in `AppData`, for that filter and the project form.
- `compileSdk` stays at 37: the notifications package needs it. `timezone` loads `latest_all.dart`, because phones report old names such as `Asia/Calcutta`.
- Tests load the real fonts, and use `.hitTestable()` because hidden tabs stay mounted.
