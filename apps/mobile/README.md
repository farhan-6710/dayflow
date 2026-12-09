# DayFlow Mobile

The DayFlow app in Flutter, for iOS and Android. This is a **UI-only preview**: everything runs on dummy data in memory, and nothing connects to a database, account or network.

## Run it

Needs Flutter 3.47 or newer (stable) and Xcode for iOS or Android Studio for Android.

```bash
flutter pub get
```

```bash
flutter run
```

## Check it

```bash
dart format .
```

```bash
flutter analyze
```

```bash
flutter test
```

## Good to know

- Sign in with the demo account shown on the screen (or use Google or the demo button). Sign out in the drawer returns to it.
- Adds, edits and deletes work on the dummy data in `lib/constants/dummy_data/`, and reset when the app restarts.
- Daily Reminders opens from the menu icon at the top left. Tap a project or client for its page.
- More → Client Portal opens the client portal as the dummy client Eat Rite; More → Workspace Portal comes back.

Docs are in [docs/](../../docs/mobile/): the [design](../../docs/mobile/DESIGN.md), [architecture](../../docs/mobile/ARCHITECTURE.md), [rules](../../docs/mobile/RULES.md), [tasks](../../docs/mobile/TASKS.md) and [memory](../../docs/mobile/MEMORY.md).
