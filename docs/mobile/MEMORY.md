# Memory — DayFlow (mobile)

Short facts for future sessions. Project-wide decisions: [docs/MEMORY.md](../MEMORY.md).

## Status

- 2026-11-05: the owner chose Flutter and removed the Expo app. The first milestone is UI only, matching `images/DayFlow Mobile App Showcase.png`, described in [DESIGN.md](./DESIGN.md). The database comes later.
- 2026-11-05: UI phases 1 to 9 built and checked on an iPhone 16e simulator (390 wide). Android hasn't been built.
- The reference image's paper colour looks warmer than `theme.json`. Owner decided on 2026-11-05 to keep the `theme.json` colours, so don't match the image's tone.
- `tileWarm` and `tileAmber` are the only colours not in `theme.json`. The reference needs them for icon tiles.
- Young Serif's default numbers dip below the line, so `app_text_styles.dart` turns on lining figures. Without it, "14" looks wrong beside the reference.
- Flutter's default theme adds letter spacing, so the styles set it to 0.
- A new asset file needs a full `flutter run`, because hot restart doesn't pick it up.
- Widget tests must load the real fonts (`loadFonts` in `test/helpers.dart`), or they measure a blocky test font and report false overflows.
- 2026-12-09 refactor: kept behaviour and look identical (checked by rendering all 22 screens and states before and after, and comparing pixels). Flutter 3.47 moved Material to the `material_ui` package; importing `package:flutter/material.dart` now gives deprecation warnings. `dart format` rewraps long generated lines, so the brand generator writes `// dart format off`; otherwise `bun run build` reports the file stale.
- 2026-12-09: the owner asked for every screen to work on dummy data kept in a constants folder, like the web. It lives in `lib/constants/dummy_data/` and loads into in-memory `AppData` stores; it resets on restart. Dummy tasks are built around today (three months back to next month) with a fixed seed. For the month in progress, the chart totals compare the same days of both months.
- Widget tests: hidden tabs stay mounted, so use `.hitTestable()` finders, and the `scrollTo` helper (not `ensureVisible`) for anything low on a page, or taps land under the bottom bar. Pump between taps that depend on the previous rebuild.
- 2026-12-09 web parity: every web page except Flowy and the public site is on mobile, on dummy data only (owner: UI and UX first, no database or auth logic yet). The client portal opens from More as the dummy client Eat Rite (`DemoClient`); on web it finds the client by login email.
- `flutter_markdown_plus` uses the SDK's old Material types, so `Theme.of` inside it can't see the `material_ui` theme. Give it a full `MarkdownStyleSheet` (see `note_markdown_style.dart`); `MarkdownStyleSheet.fromTheme` won't compile.
- `AppCard` holds a see-through `Material`, so InkWell and ListTile taps inside it show their ink (a plain coloured box hid them).
- On this Mac, `python3` is the Xcode command-line shim and refuses to run until `sudo xcodebuild -license` is accepted. Use `node` for scripted edits.
- Flutter is installed with Homebrew (`brew install --cask flutter`) on the owner's Mac. Xcode isn't installed, so there is no iOS simulator yet.
- Bundle id is `com.dayflow.dayflow` for now. It's still an open decision below.
- Main tab headers show `BrandTitle` (logo mark + name). Android is edge-to-edge: transparent system nav, the tab bar paints behind it and its `SafeArea` lifts the icons (gesture and three-button).

## The old Expo app

- Its last commit is `54903a4`. Read any file with `git show 54903a4:apps/mobile/<path>`, or list them with `git ls-tree -r 54903a4 --name-only apps/mobile`. It was never released to a store.
- Useful files to read there: `scripts/generate-brand-assets.py` (app icons), `assets/sounds/notification_sound.wav`, and `src/services/` for the reminder logic below.
- `.env.local` and `google-services.json` were untracked and are gone. The Supabase values are the same as in `apps/web/.env`. Re-download `google-services.json` from Firebase if push resumes.

## What it learned, for when the database is connected

- The `reminders` table uses `title`, `reminder_time` ("10:00 AM") and `days_of_week`, so parse the time text to schedule alerts.
- A reminder with `is_disabled` counts as off until `disabled_until` has passed. The web turns reminders off without setting `status`, so a phone must check this or a disabled reminder will still fire.
- Sign-out must clear the phone's scheduled alerts, so it stops alerting for that account.
- Local alerts only know about reminders from the last time the app opened. Reminders added on the web don't fire until the phone opens the app.
- One user's phone can't read another's push token or create their notifications because of RLS, so push between client and owner needs a server.
- The public demo account also has to work on mobile, and app review can use it.

## Images

- `images/brand/`: logo marks, generated (512px) from the web logo webps.
- `images/illustrations/`: copied from `apps/web/public/images/dayflow/illustrations/` as screens need them.
- `images/DayFlow Mobile App Showcase.png`: the visual specification. It isn't bundled in the app.
- The iOS `AppIcon.appiconset` and Android `mipmap-*/ic_launcher.png` are generated too. If the logo changes, run `bun run icons:generate` in `apps/web`. Android adaptive and iOS dark / tinted variants are not made yet.
- Unused `images/app-icons/` (Expo leftovers) and `images/icons/` (empty-state art no screen used) were removed on 2026-12-07.

## Decisions for the owner, before the database is connected

- **App id.** The old one was `dev.expo.personalassistantapp`. Nothing was released, so it can change freely now, and it's hard to change after a store release. Suggested: `com.dayflow.mobile`.
- **Reminder Done and Missed.** The Expo app had notification action buttons, status tracking and reminder history. The web has none of these screens, so "exactly the web" would drop them.
- **Push tokens.** `expo_push_tokens` and `reminder_occurrences` were dropped on 2026-12-07 (unused; data kept in the backup). If push resumes, add a small table for FCM tokens then.
