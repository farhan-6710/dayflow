# Rules — DayFlow (mobile)

Mandatory for every change in `apps/mobile`. Shared rules (database, secrets, brand, tokens): [docs/RULES.md](../RULES.md); they win over this file. Security: [SECURITY.md](../SECURITY.md). Product: [PRD.md](../PRD.md) · Structure: [ARCHITECTURE.md](./ARCHITECTURE.md) · Look: [DESIGN.md](./DESIGN.md). These mirror the [web RULES](../web/RULES.md), adapted to Flutter and Dart.

## 1. Simplicity-first engineering

Apply KISS, YAGNI and Occam's Razor throughout the codebase.

- No needless abstraction layers, wrappers, base classes, state packages or helpers.
- Prefer a simple, specific solution over a generic one. Repetition is acceptable when it reads better.
- One function or widget does one clear thing.
- Prefer Flutter and Dart built-ins (`setState`, `ValueNotifier`, `InheritedWidget`, implicit animations) before a package.
- Handle loading, empty, invalid and unexpected states on purpose, without overengineering.
- Follow existing patterns and documented decisions. Readability and reliability beat fewer lines.

The target is beginner-friendly, production-ready Dart. Simple never means incomplete or careless.

## 2. File size (hard rule)

**No source file exceeds 120 lines**, including imports, blank lines and comments.

- Split before a file passes the limit: extract a meaningful widget, model, util or constant. Do not split cohesive code just to meet the limit.
- Exempt: the generated `lib/constants/brand_manifest.dart`, and dummy data in `lib/constants/dummy_data/` (`dart format` puts one value per line). Any other exemption is listed here with its reason.

## 3. Naming

| Item | Convention |
|------|------------|
| Files and folders | `snake_case.dart`, `snake_case/` |
| Classes, enums, typedefs, extensions | `PascalCase` |
| Variables, functions, parameters, constants | `lowerCamelCase` (Dart style; not the web's `SCREAMING_SNAKE_CASE`) |
| Private members and private widgets | leading `_` |
| Screens | `<Name>Screen` in `<name>_screen.dart` |
| Booleans | read as claims: `isActive`, `done`, `hasError` |
| Dummy data holders | `Dummy<Things>` in `dummy_<things>.dart` |

Follow [Effective Dart](https://dart.dev/effective-dart).

## 4. Architecture and folders

`screen` → `widget` → `AppData` store → service (`lib/services/`) → Supabase. Screens not connected yet still read dummy data.

| Folder (`apps/mobile/lib`) | Holds |
|--------|-------|
| `app/` | Root app, shell, destinations, bottom bar, drawer |
| `theme/` | Colours (only hex values), palette, text styles, dimensions, `ThemeData` |
| `constants/` | Assets, demo account, brand manifest (generated), `dummy_data/` |
| `models/` | Immutable data classes and small enums |
| `data/` | `AppData` (in-memory stores) and its scope |
| `utils/` | Pure helpers (dates, times) |
| `widgets/` | Widgets used by more than one feature |
| `features/<name>/` | That feature's screens, widgets, forms and logic, flat |

- Features never import other features, except `client_activities` (shared by the project, client and portal pages, as on web). Open another feature's screen by name: `Navigator.pushNamed(context, AppRoutes.x)`; `app/app_router.dart` builds it.
- Screens compose. Widgets show and collect. Reads and writes go through `AppData`; no widget changes a list directly.
- Pure logic (stats, schedules, filters) lives in plain Dart files or model methods with no widgets, so it can be unit tested.
- Import with `package:dayflow/...` (lint `always_use_package_imports`). Material comes from `package:material_ui/material_ui.dart`.

## 5. One source of truth

- Brand copy from `lib/constants/brand_manifest.dart`, generated from the root `brandManifest.json`. Never type the name, tagline or portal names.
- Colours from `lib/theme/app_colors.dart` (copied from `shared/brand/theme.json`) through `context.palette`. No colour literals in features, except a project's own stored colour.
- Spacing, radii, sizes and shadows from `lib/theme/app_dimensions.dart`. Text styles from `AppTextStyles`.
- Shared component looks (button shape, input borders) in `AppTheme`, not in each widget.
- Dummy data only in `lib/constants/dummy_data/`, never inside widgets.

## 6. UI/UX and components

- Follow [DESIGN.md](./DESIGN.md) and the reference image. Do not redesign.
- Every screen works from 310 wide up to tablets, in light and dark, with large text, and respects reduced motion.
- Every list screen has an empty state. Status is never shown by colour alone.
- Confirm every delete with `showAppConfirmDialog`, naming what goes. Toast after every add, edit and delete; never fail silently.
- Never fail validation silently: keep Save tappable, show the error under the field and toast what is missing.
- One primary action per page (the `+`); row actions in `AppRowMenu`.
- Small widget classes, not helper methods that return widgets. Keep a widget used by one file private (`_Name`). Use `const` wherever possible.
- Tap targets at least 48 by 48. Label icon buttons for screen readers. Every control does what its label says; a control with no real target says so in a toast.
- Icons from Material's outlined set. Ovo and Young Serif have one weight: never bold them.

## 7. Functions, state and errors

- One responsibility per function. Early returns instead of deep nesting; name complex conditions.
- Simplest state that works: `setState` first, then a shared notifier only when several screens use the same data (`AppData`).
- Never keep two copies of the same state. Derive counts and totals from the lists instead of storing them.
- Models are immutable. Update by replacing the item or list (`copyWith`, new lists), never by mutating.
- Dispose controllers, focus nodes and timers.
- Check `context.mounted` after every `await` before using `context`.
- Validate input at the boundary (forms). Show clear messages. Never swallow an error.

## 8. Dart and quality

- Sound null safety; no `dynamic` and no needless `!` or `as`.
- Type public APIs: parameters, returns and fields.
- A widget's parameters live in its class. Types used across features go in `models/`.
- Every public class and widget has a short `///` comment saying what it is for; comment the why of anything not obvious.
- Remove unused code, files and dependencies. Add a package only under [DESIGN.md](./DESIGN.md#dependencies).

## 9. Security and scope

- Auth, reminders, tasks and todos use Supabase (same project as web); reminder alerts are local notifications ([REMINDERS.md](./REMINDERS.md)). Every other screen still runs on in-memory dummy data until its phase connects it. supabase-dart sorts descending by default: always pass `ascending:`. No Firebase or analytics yet.
- Supabase calls only in `lib/services/`; table and column names only in `services/db.dart`. Widget tests use the fakes in `test/fakes.dart`, never the network.
- No secrets in code. The demo account is public by design (as on web).
- Build nothing outside the [PRD](../PRD.md) and [DESIGN.md](./DESIGN.md).
- Never claim a feature works unless it is implemented and verified.

## 10. Workflow

1. Understand the code and docs first. Work in small, verifiable steps; keep the app running.
2. Run `dart format .`, `flutter analyze` (no issues) and `flutter test` (all pass).
3. Check on a phone simulator, or with widget tests at 310 / 390 / 430 / 768 wide, light and dark, and large text.
4. Update [TASKS.md](./TASKS.md), [MEMORY.md](./MEMORY.md) and any doc the change affects. Never mark work done without verification.
