# DayFlow mobile

Flutter app for Android and iOS. All its data comes from the Express API in `apps/web/server`, as for web; it never talks to Supabase.

## Commands (from `apps/mobile`)

```bash
# needs the server running (apps/web/server) and its address in env.json
flutter run --dart-define-from-file=env.json            # env.json: copy env.example.json (git-ignored)
flutter build apk --release --dart-define-from-file=env.json
dart format .
flutter analyze
flutter test
```

Verify before claiming done: format, analyze (no issues), tests, and a check on the Android emulator (a release build for anything network or notification related).

@../../docs/mobile/RULES.md

Read when the task needs it: `docs/mobile/ARCHITECTURE.md`, `docs/mobile/DESIGN.md`, `docs/mobile/TASKS.md`, `docs/mobile/MEMORY.md`, `docs/mobile/REMINDERS.md`.
