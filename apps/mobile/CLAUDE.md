# DayFlow mobile

Flutter app for Android and iOS. Needs the server running.

Copy `env.example.json` to `env.json` and set `API_URL`:
- Android emulator: `http://10.0.2.2:4000`
- iOS simulator: `http://localhost:4000`
- A phone on the same Wi-Fi: your computer's address, such as `http://192.168.1.20:4000`

```bash
flutter run --dart-define-from-file=env.json
flutter build apk --release --dart-define-from-file=env.json
dart format .
flutter analyze
flutter test
```

Before calling work done: format, analyze, tests, and a look at the changed screens.
