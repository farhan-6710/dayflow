# DayFlow mobile

Flutter app for Android and iOS.

Copy `env.example.json` to `env.json`. It holds only two public addresses:
- `API_URL`: the server. The live one is `https://dayflow-api-eo4x.onrender.com`. For a local server: `http://10.0.2.2:4000` on the Android emulator, `http://localhost:4000` on the iOS simulator, or your computer's address on the same Wi-Fi, such as `http://192.168.1.20:4000`
- `WEB_URL`: the website, `https://dayflow-web-version.vercel.app`

```bash
flutter run --dart-define-from-file=env.json
dart format .
flutter analyze
flutter test
```

Put a new build on a phone connected by USB (USB debugging on). `-r` keeps the app's data:

```bash
flutter build apk --release --dart-define-from-file=env.json
/opt/homebrew/share/android-commandlinetools/platform-tools/adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Before calling work done: format, analyze, tests, and a look at the changed screens.
