# DayFlow Mobile

The DayFlow app in Flutter, for iOS and Android. It shows the same data as the web app, through the same Express API (`apps/web/server`).

## Run it

Needs Flutter 3.47 or newer (stable), and Xcode for iOS or Android Studio for Android.

1. Start the server: see [the main README](../../README.md#setup).
2. Copy `env.example.json` to `env.json` and set `API_URL`:
   - Android emulator: `http://10.0.2.2:4000`
   - iOS simulator: `http://localhost:4000`
   - A real phone on the same Wi-Fi: your computer's address, such as `http://192.168.1.20:4000`
3. Run the app:

```bash
flutter run --dart-define-from-file=env.json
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

Docs: [design](../../docs/mobile/DESIGN.md), [architecture](../../docs/mobile/ARCHITECTURE.md), [rules](../../docs/mobile/RULES.md), [tasks](../../docs/mobile/TASKS.md), [memory](../../docs/mobile/MEMORY.md) and [reminders](../../docs/mobile/REMINDERS.md).
