# DayFlow mobile

Flutter app for Android and iOS on the same Supabase project as web. Sign-in, Daily Reminders, tasks and todos use Supabase; other screens still run on sample data until their phase connects them.

## Commands (from `apps/mobile`)

```bash
flutter run --dart-define-from-file=env.json            # env.json: copy env.example.json (git-ignored)
flutter build apk --release --dart-define-from-file=env.json
dart format .
flutter analyze
flutter test
```

Verify before claiming done: format, analyze (no issues), tests, and a check on the Android emulator (a release build for anything network or notification related).

@../../docs/mobile/RULES.md
@../../docs/mobile/MEMORY.md

Read when the task touches them: [ARCHITECTURE](../../docs/mobile/ARCHITECTURE.md), [DESIGN](../../docs/mobile/DESIGN.md), [TASKS](../../docs/mobile/TASKS.md), [REMINDERS](../../docs/mobile/REMINDERS.md).
