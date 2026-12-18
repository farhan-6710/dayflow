# Memory — DayFlow (mobile)

Short facts for future sessions. Project-wide decisions: [docs/MEMORY.md](../MEMORY.md).

## Status

- 2026-11-05: the owner chose Flutter and removed the Expo app. The look follows `images/DayFlow Mobile App Showcase.png`, described in [DESIGN.md](./DESIGN.md).
- 2026-12-19: the whole app moved to the Express API (owner decision), so it has no Supabase package or key. The sample data is now only in `test/`. Like the web, it has a chat instead of calls, and "Private notes" instead of "Conversation".
- The reference image's paper colour looks warmer than `theme.json`. Owner decided on 2026-11-05 to keep the `theme.json` colours, so don't match the image's tone.
- `tileWarm` and `tileAmber` are the only colours not in `theme.json`. The reference needs them for icon tiles.
- Young Serif's default numbers dip below the line, so `app_text_styles.dart` turns on lining figures. Without it, "14" looks wrong beside the reference.
- Flutter's default theme adds letter spacing, so the styles set it to 0.
- A new asset file needs a full `flutter run`, because hot restart doesn't pick it up.
- Widget tests must load the real fonts (`loadFonts` in `test/helpers.dart`), or they measure a blocky test font and report false overflows.
- Flutter 3.47 moved Material to the `material_ui` package; importing `package:flutter/material.dart` now gives deprecation warnings. `dart format` rewraps long generated lines, so the brand generator writes `// dart format off`; otherwise `bun run build` reports the file stale.
- For the month in progress, the chart totals compare the same days of both months.
- Widget tests: hidden tabs stay mounted, so use `.hitTestable()` finders, and the `scrollTo` helper (not `ensureVisible`) for anything low on a page, or taps land under the bottom bar. Pump between taps that depend on the previous rebuild.
- Video calls open in the phone's browser (`WEB_URL/meet/<id>`), which needs a sign-in there. A call inside the app would need the `flutter_webrtc` package.
- Portal access is turned on and off on web only. The app shows its state on the client's page.
- `flutter_markdown_plus` uses the SDK's old Material types, so `Theme.of` inside it can't see the `material_ui` theme. Give it a full `MarkdownStyleSheet` (see `note_markdown_style.dart`); `MarkdownStyleSheet.fromTheme` won't compile.
- `AppCard` holds a see-through `Material`, so InkWell and ListTile taps inside it show their ink (a plain coloured box hid them).
- Flutter is installed with Homebrew (`brew install --cask flutter`) on the owner's Mac. Xcode isn't installed, so there is no iOS simulator yet.
- Bundle id is `com.dayflow.dayflow` for now. It's still an open decision below.
- Main tab headers show `BrandTitle` (logo mark + name). Android is edge-to-edge: transparent system nav, the tab bar paints behind it and its `SafeArea` lifts the icons (gesture and three-button).

- 2026-12-09: the owner chose phone-scheduled reminder alerts with no paid service and no cron ([REMINDERS.md](./REMINDERS.md)). Remote push (FCM) is only for telling a closed phone that a reminder changed elsewhere, and waits on the owner. `workmanager` background fetch was rejected: late or skipped runs, and a second isolate refreshing the session can collide with the app's refresh and sign the user out.
- `INTERNET` must be in `src/main/AndroidManifest.xml`. With it only in the debug manifest, release builds had no network. Supabase does not accept `dayflow://auth/callback` as a redirect address, so links go through the desktop bridge page.
- 2026-12-10: owner saw no reminder alert on the release build. Two causes, both reproduced on the emulator: a reminder added on web while the app was open was never fetched (now: refresh every minute while in front; `lifecycleState` is null on a fresh start, so null counts as in front), and with "Alarms & reminders" off (the Android 14+ default, reset on reinstall) alarms get a one-hour window. The hint card is on Home now, not only on Reminders. After granting it, a web-added reminder fired at the exact second with the app open.
- 2026-12-10 (later): still late on the owner's phone. Fix: `USE_EXACT_ALARM` (granted at install on Android 13+; `SCHEDULE_EXACT_ALARM` now only up to API 32), and `ReminderAlerts` skips a sync that changes nothing (`Reminder.alertPlan`), because the every-minute rebuild moved an alert still waiting in its window to next week. Verified on the emulator with "Alarms & reminders" denied: alarms `window=0 exactAllowReason=policy_permission`; fired on the minute with the app open (13:12:00.014) and with the process killed (18:00:00.141); alarms unchanged across a minute's resync.
- Forgot password opens the web form instead of resetting in the app: Supabase uses PKCE, so a reset link must finish in the same browser or app that asked for it.
- Tasks: the table has one `due_time`, so a task lasts an hour (`Task.minutes`), as on web; the form has no end time. `due_date` and `due_time` can be null (web and Flowy can make such tasks): no-time tasks sort first, no-day tasks don't show on the calendar but still count. The app does not show `description` and `priority`, but sends them back on every save, because the server replaces the whole row.
- Flutter 3.50 needs AGP 9.1.1 or newer and asks for Gradle 9.5.0. `compileSdk` is pinned to 37 because `flutter_local_notifications` and `androidx.core` 1.19 require it.
- Verified on the Android emulator on 2026-12-09: an alert fired at the exact minute with the app process killed, and sign-out cancels every alarm. iOS is not tested.
- 2026-12-17: owner's phone got no alert for a reminder edited on the phone. Likely cause, not yet confirmed on the device: `timezone/data/latest.dart` leaves out old zone names that many Android phones report (`Asia/Calcutta`, `US/Pacific`, `GMT`), so `tz.getLocation` threw, `ReminderData` only logged it, and no alert was scheduled. `LocalZone` now loads `latest_all.dart` and falls back to UTC. The emulator never showed it because it reports a zone name the small data set has. After the fix, the owner's phone fired alerts with the app in the background and fully closed (the first try failed until the app was opened once to resync).
- 2026-12-17: the reminder sound is the Expo app's `notification_sound.wav` (1.2 s, mono 44.1 kHz), taken from commit `54903a4`. The `.wav` was added to `ios/Runner.xcodeproj/project.pbxproj` by hand (ids `D5A0C0DE2F0000010000000{1,2}`), since Xcode isn't installed; check it opens cleanly in Xcode later.
- 2026-12-17: the Android SDK is the Homebrew `android-commandlinetools` cask at `/opt/homebrew/share/android-commandlinetools` (platform 37.0, build-tools 37.0.0), with JDK 21 from the `openjdk@21` formula; both set through `flutter config --android-sdk` / `--jdk-dir`. The `temurin` cask needs sudo, so it wasn't used.
- `flutter_local_notifications` needs core library desugaring (`android/app/build.gradle.kts`) and its two receivers in the manifest. Resync uses `cancelAllPendingNotifications`, not `cancelAll`, so alerts already in the tray stay.

## The old Expo app

- Its last commit is `54903a4`. Read any file with `git show 54903a4:apps/mobile/<path>`, or list them with `git ls-tree -r 54903a4 --name-only apps/mobile`. It was never released to a store.
- Useful files to read there: `scripts/generate-brand-assets.py` (app icons), `assets/sounds/notification_sound.wav`, and `src/services/` for the reminder logic below.
- `google-services.json` was untracked and is gone. Re-download `google-services.json` from Firebase if push resumes.

## Reminder facts

- A reminder with `is_disabled` counts as off until `disabled_until` has passed. The web turns reminders off without setting `status`, so the phone must check this.
- Sign-out must clear the phone's scheduled alerts, so it stops alerting for that account.

## Images

- `images/brand/`: logo marks, generated (512px) from the web logo webps.
- `images/illustrations/`: copied from `apps/web/client/public/images/dayflow/illustrations/` as screens need them.
- `images/DayFlow Mobile App Showcase.png`: the visual specification. It isn't bundled in the app.
- The iOS `AppIcon.appiconset`, Android `mipmap-*/ic_launcher.png` and the notification icon `drawable-*/ic_stat_dayflow.png` (white mark on clear, trimmed to the mark, 24dp) are generated too. `res/raw/keep.xml` keeps the notification icon in release builds, which drop resources only looked up by name. If the logo changes, run `bun run icons:generate` in `apps/web/client`. Android adaptive and iOS dark / tinted variants are not made yet.
- Unused `images/app-icons/` (Expo leftovers) and `images/icons/` (empty-state art no screen used) were removed on 2026-12-07.

## Decisions for the owner

- **App id.** The old one was `dev.expo.personalassistantapp`. Nothing was released, so it can change freely now, and it's hard to change after a store release. Suggested: `com.dayflow.mobile`.
- **Reminder Done and Missed.** The Expo app had notification action buttons, status tracking and reminder history. The web has none of these screens, so "exactly the web" would drop them.
- **Push tokens.** `expo_push_tokens` and `reminder_occurrences` were dropped on 2026-12-07 (unused; data kept in the backup). If push resumes, add a small table for FCM tokens then.
