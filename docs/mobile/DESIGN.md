# Design (mobile)

The same paper, charcoal and coral look as [web](../web/DESIGN.md), in a phone layout. `apps/mobile/images/DayFlow Mobile App Showcase.png` shows the look, not today's pages. Where its colours differ, `theme.json` wins.

## Look
- Colours in `theme/app_colors.dart`, copied from `theme.json`, plus a few coral ones. Both themes fill in the same names (`AppPalette`), and widgets only use `context.palette`.
- **Every surface follows the theme:** all light in light, all dark in dark. From back to front: `background`, then `card` for cards, sheets, menus, dialogs, toasts and the bottom bar. Only main buttons and chosen weekdays (`primary`) stand out in the opposite tone.
- **Coral is the brand colour, the same in both themes.** Colour always means something, nothing is coloured for decoration:
  - **Solid coral** (`accent`, with `onAccent` on it): the chosen day, the `+` of a card, your own chat messages, and a switch that is on.
  - **Soft coral** (`accentSoft`): only behind a chip, such as a date (`SoftChip`).
  - **Coral lines and small text** (`accentText`): what is waiting for you (the box to tick, the bell), and text you can tap.
  - **Green** (`success`, `successText`): done.
  - **A project's own colour:** its icon, its card on Home and the icons of its details.
- Rows on Home look the same in every card: a coral box to tick or a coral bell in a thin neutral border, the title, a soft chip, and the three dots to edit or delete. A status chip (`StatusChip`) is a light tint of its colour.
- Ovo for text, Young Serif for titles and numbers. Never bold them.
- Sizes from `app_dimensions.dart`: page edge 16, card corner 16, tap area 48.
- Compact text (`app_text_styles.dart`): page title 19, section 17, card title and text 15.5, small 13 to 14.5. A control may look smaller than 48, but its tap area may not.
- Short animations, none with reduced motion.
- Our own icons (`AppIcons`, SVG in `images/icons/`) for pages, the menu, projects and reminders: a 24 grid, 1.4 round lines, a soft fill. Material's rounded icons for small actions.

## Layout
- **Portrait:** Home, Tasks, Projects, Reminders and Profile at the bottom, without coral: the open tab is a tile in the text colour (`foreground`) with a `background` icon, the others are muted. **Landscape:** no bottom bar, it takes too much height.
- The menu (top right, `AppMenu`) leads to every page, in every orientation. It is a full-height sheet with square corners and a thin border on its left. Its top looks like the banner: who is signed in (opens the profile), the date, today's progress and what is up next (`MenuToday`). Each page has a line on what is going on there, then come dark mode, Settings and, at the bottom, Sign out.
- **Every page** starts with a banner (`PageBanner`) that says something useful: the month's progress, the next alert, the project. It has the colour of a card (`card`), with faint waves in it (`BannerArt`) and a thin border with round corners at the bottom. Only the note page has none, because it is for writing.
- The bar on top is one piece with the banner. Once the banner has scrolled away, the waves fade out and the bar gets a line under it (`PageScaffold`).
- Below the banner, content sits in cards (`SectionCard`): a heading, a line that sums it up, `+` on the right, rows with thin lines, and at most one text button at the bottom.
- The heading of a list has a faint drawing of what the card is about (`CardArt`: a calendar, a list, a bell, folders). It fades out downwards, before the rows.
- **Home:** the time, an arc of the day and what is up next. Then Tasks (today, overdue, upcoming), To-do list, recent projects and Reminders. No greeting, statistics or charts.
- From 600 wide, Home and Tasks show two columns (`TwoColumns`). Content is never wider than 960.
- Pages on top have a back arrow. One main action per card, the `+`.
- Rows have a menu (`AppRowMenu`). Forms are bottom sheets.

## Every screen
- Works from 310 wide to tablets, in light and dark, with large text.
- Shows loading, error and empty states (`LoadView`, `AppEmptyState`). Status is never shown by colour alone.
- Confirms a delete (`showAppConfirmDialog`) and shows a toast after each change.
