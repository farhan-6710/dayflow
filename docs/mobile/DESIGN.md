# Design (mobile)

The same paper, charcoal and coral look as [web](../web/DESIGN.md), in a phone layout. `apps/mobile/images/DayFlow Mobile App Showcase.png` shows the look, not today's pages. Where its colours differ, `theme.json` wins.

## Look
- Colours in `theme/app_colors.dart`, copied from `theme.json`. Use them through `context.palette`.
- Ovo for text, Young Serif for titles and numbers. Never bold them.
- Sizes from `app_dimensions.dart`: page edge 16, card corner 16, tap area 48.
- Compact text (`app_text_styles.dart`): page title 18, section 16, card title and text 14.5, small 12 to 13.5. A control may look smaller than 48, but its tap area may not.
- Short animations, none with reduced motion. Material outlined icons.

## Layout
- **Portrait:** Home, Tasks, Projects, Reminders and Profile at the bottom. **Landscape:** no bottom bar, it takes too much height.
- The menu (top right, `AppMenu`) leads to every page, in every orientation. Its charcoal top opens the profile. Each page has a line on what is going on there, then come dark mode, Settings and, at the bottom, Sign out.
- **Home** starts with a charcoal banner, the same in light and dark: the time, the date, an arc of the day, and what is up next. Below it, one card for each thing to act on (`HomeCard`): Tasks (today, overdue, upcoming), To-do list and Reminders, each with its own `+`, and a strip of recent projects. No greeting, statistics or charts.
- From 600 wide, Home and Tasks show two columns (`TwoColumns`). Content is never wider than 960.
- Pages on top have a back arrow. One main action per page or Home card, the `+`.
- Lists are cards with a menu (`AppRowMenu`). Forms are bottom sheets.

## Every screen
- Works from 310 wide to tablets, in light and dark, with large text.
- Shows loading, error and empty states (`LoadView`, `AppEmptyState`). Status is never shown by colour alone.
- Confirms a delete (`showAppConfirmDialog`) and shows a toast after each change.
