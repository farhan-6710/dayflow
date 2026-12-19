# Design (mobile)

The same paper, charcoal and coral look as [web](../web/DESIGN.md), in a phone layout. `apps/mobile/images/DayFlow Mobile App Showcase.png` shows the look, not today's pages. Where its colours differ, `theme.json` wins.

## Look
- Colours in `theme/app_colors.dart`, copied from `theme.json`. Use them through `context.palette`.
- Ovo for text, Young Serif for titles and numbers. Never bold them.
- Sizes from `app_dimensions.dart`: page edge 16, card corner 16, tap area 48.
- Compact text (`app_text_styles.dart`): page title 18, section 16, card title and text 14.5, small 12 to 13.5. A control may look smaller than 48, but its tap area may not.
- Short animations, none with reduced motion.
- Our own icons (`AppIcons`, SVG in `images/icons/`) for pages, the menu, projects and reminders: a 24 grid, 1.7 round lines, a soft fill. Material's rounded icons for small actions.

## Layout
- **Portrait:** Home, Tasks, Projects, Reminders and Profile at the bottom. **Landscape:** no bottom bar, it takes too much height.
- The menu (top right, `AppMenu`) leads to every page, in every orientation. Its charcoal top opens the profile. Each page has a line on what is going on there, then come dark mode, Settings and, at the bottom, Sign out.
- **Every page** starts with a charcoal banner (`PageBanner`), the same in light and dark, that says something useful: the month's progress, the next alert, the project. Only the note page has none, because it is for writing.
- The bar on top is one piece with the banner. Once the banner has scrolled away, it takes the colour of the page and gets a line under it (`PageScaffold`).
- Below the banner, content sits in cards (`SectionCard`): a heading, a line that sums it up, `+` on the right, rows with thin lines, and at most one text button at the bottom.
- **Home:** the time, an arc of the day and what is up next. Then Tasks (today, overdue, upcoming), To-do list, recent projects and Reminders. No greeting, statistics or charts.
- From 600 wide, Home and Tasks show two columns (`TwoColumns`). Content is never wider than 960.
- Pages on top have a back arrow. One main action per card, the `+`.
- Rows have a menu (`AppRowMenu`). Forms are bottom sheets.

## Every screen
- Works from 310 wide to tablets, in light and dark, with large text.
- Shows loading, error and empty states (`LoadView`, `AppEmptyState`). Status is never shown by colour alone.
- Confirms a delete (`showAppConfirmDialog`) and shows a toast after each change.
