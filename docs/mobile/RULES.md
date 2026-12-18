# Rules — DayFlow (mobile)

For every change in `apps/mobile`, on top of the shared [RULES](../RULES.md), which win over this file. Structure: [ARCHITECTURE](./ARCHITECTURE.md) · Look: [DESIGN](./DESIGN.md) · Reminders: [REMINDERS](./REMINDERS.md).

## Code
- Flutter and Dart built-ins (`setState`, `ValueNotifier`, `InheritedWidget`, implicit animations) before a package. No base classes or state packages without a need. Follow [Effective Dart](https://dart.dev/effective-dart).
- 120-line exemptions: the generated `lib/constants/brand_manifest.dart` and the sample data in `test/dummy_data/`. Any other exemption is listed here with its reason.
- Sound null safety: no `dynamic`, no needless `!` or `as`. Type public parameters, returns and fields. Every public class and widget has a short `///` comment.

## Files and naming
- Files and folders `snake_case`; classes, enums and extensions `PascalCase`; variables, functions and constants `lowerCamelCase`; private members and widgets start with `_`. Screens are `<Name>Screen` in `<name>_screen.dart`; booleans read as claims (`isActive`, `hasError`).
- Import with `package:dayflow/...`; Material comes from `package:material_ui/material_ui.dart`.

## Structure
- `screen` → `widget` → `AppData` list → service (`lib/services/`) → Express. The app talks only to our own server, never to Supabase.
- Features never import other features, except `client_activities`. Open another feature's screen with `Navigator.pushNamed(context, AppRoutes.x)`.
- Screens compose, widgets show and collect, reads and writes go through `AppData`. Pure logic (stats, schedules, filters) lives in plain Dart so it can be unit tested.
- Models are immutable: replace items or lists (`copyWith`), never mutate. Derive counts instead of storing them. Dispose controllers, focus nodes and timers; check `context.mounted` after every `await`.

## One source of truth
- Brand values from `lib/constants/brand_manifest.dart` (generated). Colours from `lib/theme/app_colors.dart` through `context.palette`, no colour literals in features (a project's stored colour is the exception). Spacing, radii, sizes and shadows from `app_dimensions.dart`; text styles from `AppTextStyles`; shared component looks in `AppTheme`.

## UI
- Follow [DESIGN.md](./DESIGN.md) and the reference image; do not redesign. Every screen works from 310 wide to tablets, light and dark, large text, reduced motion.
- Every list screen has an empty state; status is never shown by colour alone. Confirm deletes with `showAppConfirmDialog`; toast after every add, edit and delete. Keep Save tappable, show errors under the field and toast what is missing.
- One primary action per page (the `+`), row actions in `AppRowMenu`. Small widget classes, not helper methods returning widgets; `const` wherever possible. Tap targets at least 48×48, labelled icon buttons. Material outlined icons. Never bold Ovo or Young Serif.

## Data and scope
- Requests only in `lib/services/`, through `ApiClient`; one service per API area. Save to the server first and change the list once it worked. Every save shows its result, and a failure shows the server's message. Every screen with server data shows loading, empty and error states.
- Addresses come only from `constants/app_urls.dart`. Widget tests use `test/fake_server.dart`, never the network: a new API call needs its answer there.
- No Firebase or analytics yet. The demo account is public by design. Add a package only under [DESIGN.md](./DESIGN.md#dependencies).

## Done means verified
- `dart format .`, `flutter analyze` (no issues) and `flutter test` pass, and you have checked on an emulator or with widget tests at 310 / 390 / 430 / 768 wide, light and dark, large text.
