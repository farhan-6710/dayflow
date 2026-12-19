# Architecture (mobile)

```text
screen → AppData → service → ApiClient ─► Express server ─► Supabase
```

The same API as web ([list](../web/ARCHITECTURE.md#api)).

## Where things are

```text
apps/mobile/lib/
  main.dart
  app/         who is signed in, the tabs and the page routes
  features/    one folder per area, with its screen and widgets
  widgets/     widgets that several features use
  data/        AppData: the lists loaded from the server
  services/    the API calls, one file per area
  models/      data classes
  theme/ constants/ utils/
apps/mobile/test/   tests, with a server in memory (fake_server.dart)
```

## How it works
- `ApiClient` adds the login token, renews it and turns a failure into an error with the server's message. A `401` signs out. No connection never does.
- `AppData` loads the lists on sign-in and when the app comes back to the front. A change goes to the server first, then the list changes.
- Google and email links come back through the web page `/auth/desktop-oauth-bridge` to `dayflow://auth/callback`. Forgot password opens the web form.
- Video calls open `WEB_URL/meet/<id>` in the browser.

## Reminder alerts

The phone schedules its own alerts (`flutter_local_notifications`), so they work offline and with the app closed.

- They are scheduled again on sign-in, when the app opens, every minute while it is open, and after each change. Signing out cancels them.
- A reminder changed on web reaches a closed phone only when the app opens next. A push message (Firebase) would solve that.
- `USE_EXACT_ALARM` makes alerts fire on the minute on Android 13+. Google Play allows it only for apps about alarms or calendars, so the store page must say so.
- A new alert sound needs a new channel id, because Android keeps the old one.
- iOS keeps at most 64 alerts.

## Good to know
- Material comes from the `material_ui` package. `flutter/material.dart` is deprecated.
- `flutter_markdown_plus` cannot see our theme, so `note_markdown_style.dart` sets every style.
- `PUT` replaces the whole row, so models also carry values the app does not show, such as a task's priority.
- `compileSdk` stays at 37: the notifications package needs it. `timezone` loads `latest_all.dart`, because phones report old names such as `Asia/Calcutta`.
- Tests load the real fonts, and use `.hitTestable()` because hidden tabs stay mounted.
