# Reminders — DayFlow (mobile)

How the phone shows reminder alerts on time, at no cost, with as few moving parts as possible. Rules: [RULES.md](./RULES.md) · Data: [DATABASE.md](../DATABASE.md) · Web behaviour: `apps/web/client/src/components/reminders/`.

## Requirements

1. A reminder alerts at its time on its days, even when the app is closed.
2. A reminder added, changed, turned off or deleted anywhere (phone, web, Flowy) reaches the phone.
3. Free. No paid service, and no cron or job unless it is needed.
4. Same data as web: the `reminders` table (`title`, `description`, `reminder_time` like `"7:00 AM"`, `days_of_week` like `{mon,wed}`, `is_disabled`, `disabled_until`). No schema change for 1.

## Decision

**The phone schedules its own alerts.** A reminder is a fixed weekly schedule, so the phone can hand it to the operating system once, and the OS fires it at the right minute, offline, with the app closed. No server sends anything at reminder time, so no cron and no job.

Package: `flutter_local_notifications` (with `timezone` and `flutter_timezone`). `LocalZone` loads the full zone data (`latest_all.dart`), because many phones report old zone names such as `Asia/Calcutta`; an unknown name falls back to UTC. Alerts play `notification_sound.wav` (Android `res/raw`, iOS `Runner`). Android sets a channel's sound only when it is created, so changing the sound means a new channel id (now `reminders_sound`) and deleting the old one. One weekly alert per reminder per chosen day (`matchDateTimeComponents: dayOfWeekAndTime`), or one daily alert when every day is chosen. All of them are rebuilt from the list on every sync: cancel all, then schedule the active ones. A reminder that is off until a date starts its weekly alerts on the first day after that date.

**When the phone syncs** (fetches `reminders` and rebuilds the alerts):

- after sign-in and on app start with a saved session,
- every time the app comes back to the front,
- every minute while the app is open (as the web tab does), so a reminder added on web while the phone app is open still gets its alert,
- after every add, edit or delete on the phone,
- sign-out cancels every alert, so a signed-out phone never alerts for that account.

**On time:** Android 13+ asks for notification permission at the first sync. Exact alerts use `USE_EXACT_ALARM`, which Android 13+ grants at install, so every alert fires on its minute with no setting to find (`SCHEDULE_EXACT_ALARM`, off by default on Android 14+, gave a one-hour window and alerts up to an hour late). Android 12 uses `SCHEDULE_EXACT_ALARM`, on by default there; if a user turns it off, Home and the Reminders screen show a short hint with an "Allow on-time alerts" button. Google Play allows `USE_EXACT_ALARM` only for apps whose core feature is alarms or a calendar; DayFlow's reminders and task calendar fit, but the listing must say so when it ships.

**No needless rebuilds:** a sync whose reminders, time zone and exact/inexact mode match the last one leaves the alarms alone. Rebuilding after an alert's minute, while Android still holds it, would move it to its next day and skip this one.

## The one gap, and how Phase 4 closes it

Without a push, a reminder added or changed on the **web while the phone app is closed or in the background** reaches the phone only when the app is next opened. Reminders set up ahead of time are unaffected, since the phone already has them.

Closing that gap needs a message from the server, and that means Firebase Cloud Messaging (FCM). FCM is free. It is still event-driven, not a cron:

1. A Database Webhook on `df_reminders` (insert, update, delete) calls one Edge Function, `reminder-push`.
2. The function sends a data message with the changed reminder to that user's phones through FCM.
3. The app's background handler schedules or cancels that one reminder locally. It does not call Supabase in the background, so there is no second session to keep in step.

It needs, from the owner: a free Firebase project (`google-services.json`, and an APNs key for iOS), a service-account key as a Supabase secret, and a new migration (`009` or later) (a `push_tokens` table with RLS, plus the webhook). The phone still schedules every alert itself; FCM only tells it that something changed.

Rejected: a background fetch every 15 minutes (`workmanager`). Android may run it hours late in Doze, iOS may not run it at all, and refreshing the session in a second isolate can collide with the app's own refresh and sign the user out.

Rejected: FCM sending the alert itself at reminder time. That needs a job running every minute.

## Phases

| Phase | What | Needs |
|-------|------|-------|
| 1 ✅ | Supabase client, sign in (email, demo, Google), sign up, forgot password (web form), Settings password and email, sign out | `env.json` with the public URL and publishable key |
| 2 ✅ | Reminders screen reads and writes the `reminders` table; "Turn off for now" and "Off until", as on web; pull to refresh; loading, empty and error states | — |
| 3 ✅ | Local alerts: permissions, scheduling, sync on start, resume and every change, cancel on sign-out | — |
| 4 | FCM change push (above) | Owner: Firebase project, secret, approve a new migration (`009` or later) |

## Limits

- iOS keeps at most 64 pending alerts, so about nine reminders on separate days. Not tested yet (no Xcode on the build Mac).
- Some Android makers (Xiaomi, Oppo, Vivo, some Samsung settings) kill apps hard; a user can also mute the channel or turn on Do Not Disturb. No app can override that.
- A phone alert does not write a row to `notifications` (web does, while a tab is open). The in-app Notifications list stays as web writes it.
- Times are the phone's local time, like web, which uses the browser's.
