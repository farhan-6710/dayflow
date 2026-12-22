# Design (mobile)

The same paper, charcoal and orange look as [web](../web/DESIGN.md), in a phone layout. `apps/mobile/images/DayFlow Mobile App Showcase.png` shows the look, not today's pages. Where its colours differ, `theme.json` wins.

## Look
- Colours in `theme/app_colors.dart`, generated from `theme.json` by `bun run theme:generate` with the same names (`muted`, `brandText`, `brandSoft`; `onBrand` is `brand-foreground`). The few only the app needs (`raised`, `field`, `shadow`, `brandTextEnd`) are under `mobile` there. Both themes fill in the same names (`AppPalette`), and widgets only use `context.palette`.
- **Every surface follows the theme:** all light in light, all dark in dark. From back to front: `background` (in dark the darkest black), then `card` for cards, sheets, menus, dialogs, toasts and the bottom bar. Only main buttons, chosen weekdays and the icon of what is up next (`primary`) stand out in the opposite tone.
- **Orange is the brand colour, the same in both themes.** Colour always means something, nothing is coloured for decoration:
  - **Solid orange** (`brand`, with white `onBrand` on it): the chosen day, the `+` of a card, your own chat messages, and a switch that is on.
  - **Soft orange** (`brandSoft`): only behind a chip, such as a date (`SoftChip`).
  - **Orange lines and small text** (`brandText`): what is waiting for you (the box to tick, the bell), and text you can tap.
  - **Green** (`success`, `successText`): done.
  - **A project's own colour:** its icon and the icons of its details. Never its card.
- **Light on surfaces** (`theme/surfaces.dart`), the same as on web:
  - Cards (`AppCard`) lift slightly (`cardShadow`) and their border catches a little light at two corners (`ShineBorder`).
  - Buttons, the `+`, the chosen day and the sun of the dial are lighter on top and darker at the bottom (`raisedButton`, `raisedDecoration`), without a shadow or glow. Text buttons and icon buttons stay flat.
  - A dropdown field looks like every other field.
  - The orange to amber gradient is only for large words and thin shapes: the time on Home (`BrandText`), the passed part of the dial and the thread along the bottom of a banner (`BannerGlowLine`). Never behind small text.
- Rows on Home look the same in every card: an orange box to tick or an orange bell in a thin neutral border, the title, a soft chip, and the three dots to edit or delete. A status chip (`StatusChip`) is a light tint of its colour.
- Ovo for text, Young Serif for titles and numbers. Never bold them.
- Sizes from `app_dimensions.dart`: page edge 16, card corner 16, tap area 48.
- Compact text (`app_text_styles.dart`): page title 19, section 17, card title and text 15.5, small 13 to 14.5. A control may look smaller than 48, but its tap area may not.
- Short animations, none with reduced motion. Switching tabs slides the mark of the selected one, everywhere in 250 ms, as on web (`AppMotion`): the line of `UnderlineTabs` and the tile of the bottom bar. What the tab or page shows then comes in softly in 400 ms (`TabFadeIn`).
- Our own icons (`AppIcons`, SVG in `images/icons/`) for pages, the menu, projects and reminders: a 24 grid, 1.4 round lines, a soft fill. Material's rounded icons for small actions.

## Layout
- **Sign in:** a banner with a picture, a switch between Workspace and Client portal, then the form. Errors show above the button. The demo button says what it opens.
- **Portrait:** Home, My Calendar, Projects, Reminders and Profile at the bottom, without orange: the open tab is a tile in the text colour (`foreground`) with a `background` icon, the others are muted. **Landscape:** no bottom bar, it takes too much height.
- The menu (top right, `AppMenu`) leads to every page, in every orientation. It is a full-height sheet with square corners and a thin border on its left. Its top looks like the banner: who is signed in (opens the profile), the date, today's progress and what is up next (`MenuToday`). Each page has a line on what is going on there, then come dark mode, Settings and, at the bottom, Sign out.
- **Every page** starts with a banner (`PageBanner`) that says something useful: the month's progress, the next alert, the project. It has the colour of a card (`card`), with faint waves in it (`BannerWaves`) and a thin border with round corners at the bottom. Only the note page has none, because it is for writing.
- The bar on top is one piece with the banner. Once the banner has scrolled away, the waves fade out and the bar gets a line under it (`PageScaffold`).
- Below the banner, content sits in cards (`SectionCard`): a heading, a line that sums it up, `+` on the right, rows with thin lines, and at most one text button at the bottom.
- **Home:** the time, the day as a 24-hour dial (`DayDial`: midnight on top, like the 12 of a clock, a dot for everything to come, a tap turns the text in the middle) and what is up next (`UpNext`: a stack of cards, where a tap or a swipe sends the front one away and the next comes forward. Each has a countdown and its icon on a `primary` disc, whose orange ring fills in the last hour). Then Tasks (today, overdue, upcoming: at most 4 rows each, and a link to My Calendar for the rest), To-do list, recent projects and Reminders. A card with nothing in it shows one dashed place to tap (`EmptySlot`): "Add your first task" with a short example. The `+` in its heading hides then, so there is one thing to do. No greeting, statistics or charts.
- From 600 wide, Home and My Calendar show two columns (`TwoColumns`). Content is never wider than 960.
- Pages on top have a back arrow. One main action per card, the `+`.
- A choice between two things is a `PillSwitch`: Workspace or Client portal.
- **Flowy:** its mark in the top bar of the workspace's pages, and "Ask Flowy" in the menu. The chat rises over the page: a welcome with four questions, then bubbles (yours orange on the right, Flowy's on a card on the left). Answers type out with a soft caret; three dots while it thinks; the mark's arc turns while it works. The send key sends, and the round button stops an answer. A long press copies a bubble.
- **A reminder's form:** Title, Description, Time, then Repeat, like in a calendar app: Every day, Weekdays, Custom days or Only once, on a date. Custom days shows the weekday circles, Only once shows a Date field.
- Rows have a menu (`AppRowMenu`). Forms are bottom sheets.
- **Every menu and dropdown** opens with `showAppDropdown`: a card that fades and grows out of its button, up or down, where there is room. The choice that is on has an orange tick, Delete is red and comes last. Use `AppMenuButton` for three dots and `AppDropdownField` in a form, never Flutter's own.

## Every screen
- Works from 310 wide to tablets, in light and dark, with large text.
- Shows loading, error and empty states (`LoadView`, `AppEmptyState`). Status is never shown by colour alone.
- Confirms a delete (`showAppConfirmDialog`).
- **While a change saves:** one toast at the top in the middle (`showLoadingToast`, through `saveWithToast` and `SheetForm`) says what is going on, with a spinner on the left, and then turns into how it went. The row being changed fades and shows a spinner in place of its three dots (`SavingRow`). Quick changes that show at once (a reaction, a new order, a switch) only toast if they fail.
