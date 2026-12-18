# Design — DayFlow (mobile)

What the UI-only milestone builds. The visual specification is `apps/mobile/images/DayFlow Mobile App Showcase.png`. Rules: [RULES.md](./RULES.md). Structure: [ARCHITECTURE.md](./ARCHITECTURE.md). Progress: [TASKS.md](./TASKS.md).

**What decides the look:** the reference image first, then this file, then the [web DESIGN](../web/DESIGN.md) for anything the image does not show. Colours come only from [theme.json](../../shared/brand/theme.json); brand copy only from [brand_manifest.js](../../brand_manifest.js).

## Principles

- Same warm paper, charcoal and coral look as web, in a phone-sized layout.
- Match the reference; where the image and this file differ, the image wins.
- Light and dark everywhere, no overflow from 310 wide, 48 by 48 tap targets, status never by colour alone.

## Colour tokens

Hex values live only in `lib/theme/app_colors.dart`, copied by hand from `theme.json`. They match web (see [web DESIGN](../web/DESIGN.md#colour-tokens)): light `background #e9e4d8`, `card #f4efe4`, `primary #2e2e2e`, coral accent `#f26a4b`; dark `background #141414`, `card #1c1c1c`, `primary #d1cfc0`. Two colours exist only on mobile, for icon tiles in the reference: `tileWarm` (`#f8dfd0` light, `#3a2a23` dark) and `tileAmber` (`#f7ecd2` light, `#2e2919` dark). `tileNeutral` reuses theme values. The theme follows the device on start; the Light / Dark choice on More is not saved.

## Type

Fonts are bundled `.ttf` files (Flutter cannot use the web's `.woff2`), declared in `pubspec.yaml`.

| Family | Use |
|--------|-----|
| Ovo (`fonts/Ovo-Regular.ttf`) | Body 15, body small 13, caption 12, nav label 11.5 |
| Young Serif (`fonts/YoungSerif-Regular.ttf`) | Greeting 28, page title 22, section title 19, metric value 23, card title 15 |

Both have one weight, so never bold them. Young Serif styles turn on lining figures; letter spacing is 0. Web also uses Merriweather; mobile does not bundle it.

## Shape and spacing

`lib/theme/app_dimensions.dart`: spacing 4 / 8 / 12 / 16 / 20 / 24 (page gutter 16); radius tile 18, card 16, control 12, pill 999; tap target 48; one soft card shadow (`0x0D000000`, blur 10, offset 4).

## Motion

Short and restrained: 160 ms fading page transitions, 180 ms pill and calendar-cell changes, 200 ms bottom-nav, 2 s toasts. Page fades drop to zero under reduced motion.

## Component hierarchy

1. `lib/theme/AppTheme`: shared component looks (button shape, input fill and borders).
2. `lib/widgets/`: components used by more than one feature (`PageScaffold`, `AppCard`, `AppConfirmDialog`, `AppEmptyState`, `AppIconButton`, `AppAddButton`, `AppRowMenu`, `AppSearchField`, `AppSectionHeader`, `AppStatusChip`, `AppTextField`, `ActiveSwitch`, `BrandTitle`, `MetricGrid`, `StatusFilterRow`, `showFormSheet` / `SheetForm`, `showAppToast`).
3. `lib/features/<name>/`: the screen (`<name>_screen.dart`, composition only) and that feature's pieces.

## Screen composition

Workspace: bottom navigation with five tabs (Home, Tasks, Projects, Clients, More); a menu icon at the top left opens a drawer listing all destinations, including Daily Reminders. Client portal: Home, Projects, Alerts, More, with its own drawer. Pages opened on top have a back arrow instead of the menu icon.

| Screen | Build |
|--------|-------|
| Sign in | Brand, email and password (with visibility toggle), forgot password, Google and demo buttons, create-account link. UI only. |
| Dashboard | Greeting and date, metric cards, task-completion chart; below the chart: todo list, weekly insights, activity snapshot, time tracker. |
| Tasks Calendar | Month grid with previous and next arrows (no Month/Week/Day selector). Dark `+` button beside search. Task cards show time range, title, a Completed chip and a menu. |
| Projects | Title, search icon, `+` button. Two summary cards (Total, Active). Status pills that scroll sideways. Rows: coloured folder, name, client, menu. No type filter, chips or pagination. |
| Clients | Title, search icon, `+` button. Two summary cards (Total, Active). Search field and status pills. Rows: company, contact, Active chip, menu. |
| Daily Reminders | Title and `+` button. Cards: pale icon tile, title, description, next time, weekday chips, menu. |
| More | Profile (opens Account), Analytics, Notifications, Account and Settings, a "Portals" group (Workspace, Client), and the Light / Dark selector. The bell on Home opens Notifications and shows the unread count. |
| Project page | Back arrow, colour circle, name, status, client and last update; menu: Edit, Mark active / inactive, Delete. Tabs: Overview (activity totals for client projects, Project Details), Notes (drag to reorder, delete, open), References (links: add, open, edit, delete), Activities (client projects only). |
| Note | Title, category, Preview / Markdown tabs over the same text (Preview is read-only on mobile; web edits in place). Save is the one primary action; Duplicate and Delete in the more menu. Leaving with unsaved edits asks first. Image uploads need the Storage bucket, so they are not on mobile yet. |
| Client page | Name, status, contact; menu: Edit, Delete. Tabs: Overview (activity totals, Client Details), Projects (add one for this client), Activities, Conversation (send, edit, delete messages). |
| Client activities | Tasks, Meetings and Calls tabs with `+`. Rows: title, status badge, project, date and time, priority / venue / length, "Raised by client". Menu: Edit, Mark completed or Reopen, Delete. |
| Notifications | Reminders and Tasks cards of unread alerts, each with Mark read; "All caught up" when empty. |
| Analytics | Total tasks, Completed, Completion rate, Total notes; bars for tasks by status and notes per project. |
| Account | Profile summary (initials, name, email, role, member since), display name edit, totals, quick links. No avatar picture (it would need the network). |
| Settings | Notification switches, Appearance (dark mode, page transitions), Email, Password. |
| Client portal | Dashboard (greeting, Active projects, Tasks / Meetings completed, Calls attended, project activity), Projects (shared only), project page (totals and activities; the client raises items and edits only theirs), Alerts, Analytics (activity totals, by status, by project), Account and Settings. |
| Shared | Drawer, menus, sheets, dialogs, empty states, light and dark. These are not in the image, so they follow the web design. |

## Notes

- The image's phone frames, status bars and top banner are presentation only and are not built.
- The image's paper colour looks warmer than the tokens. The tokens win (owner decision, 2026-11-05).
- Dummy data lives in `lib/constants/dummy_data/` (15 projects and 11 clients, as in the image). Dashboard numbers are counted from the dummy tasks, so they differ from the image's 14 pending and 604 completed (owner request, 2026-12-09).
- Icons are Material's outlined set. Illustrations in `images/illustrations/` are copied from web; `images/brand/` and `images/illustrations/` are bundled in `pubspec.yaml`. Logo marks and the iOS / Android launcher icons are generated from the web logo webps by `bun run icons:generate` in `apps/web/client`.

## Dependencies

Flutter SDK plus `material_ui` (Flutter's official Material library, split out of the SDK in 3.47), and `flutter_lints` for analysis. Supabase and reminder alerts added their packages on 2026-12-09 ([ARCHITECTURE.md](./ARCHITECTURE.md#stack)). Add a package only when the SDK cannot reasonably do the job, and say why first. Web libraries were checked for Flutter equivalents on 2026-12-09, and none is needed yet:

| Web | Flutter | Decision |
|-----|---------|----------|
| shadcn/ui, Radix | Material 3 widgets themed by `AppTheme` | Built in |
| recharts | `fl_chart` | Not needed: one small `CustomPainter` draws the reference chart exactly |
| `@dnd-kit` (drag and drop) | `ReorderableListView` | Built in: todos reorder by their drag handle |
| date-fns, `react-day-picker` | `intl`, `table_calendar` | Not needed: `date_formatters.dart`, `time_text.dart`, the month grid and Material's date and time pickers cover it |
| sonner | `ScaffoldMessenger` snack bars | Built in (`showAppToast`) |
| framer-motion, Phantom | implicit animations | Built in |
| React Router | `go_router` | Not needed: no deep links or URLs in this milestone |

No state-management, networking, database, auth, calendar, animation or icon packages in this milestone.
