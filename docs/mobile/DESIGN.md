# Design (mobile)

The same paper, charcoal and coral look as [web](../web/DESIGN.md), in a phone layout. `apps/mobile/images/DayFlow Mobile App Showcase.png` shows the look. Where its colours differ, `theme.json` wins.

## Look
- Colours in `theme/app_colors.dart`, copied from `theme.json`. Use them through `context.palette`.
- Ovo for text, Young Serif for titles and numbers. Never bold them.
- Sizes from `app_dimensions.dart`: page edge 16, card corner 16, tap area 48.
- Short animations, none with reduced motion. Material outlined icons.

## Layout
- **Workspace:** Home, Tasks, Projects, Clients and More at the bottom. The drawer lists every page.
- **Client portal:** Home, Projects and More. Opened from More.
- Pages on top have a back arrow. One main action per page, the `+`.
- Lists are cards with a menu (`AppRowMenu`). Forms are bottom sheets.

## Every screen
- Works from 310 wide to tablets, in light and dark, with large text.
- Shows loading, error and empty states. Status is never shown by colour alone.
- Confirms a delete (`showAppConfirmDialog`) and shows a toast after each change.
