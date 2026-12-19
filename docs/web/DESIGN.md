# Design (web)

Warm paper, charcoal, one coral accent, serif type. Calm and easy to read.

## Colours

From [theme.json](../../shared/brand/theme.json), used as classes such as `bg-card`. No hex values in components.

| Class | Use |
|-------|-----|
| `background`, `foreground` | Page and text |
| `card`, `popover` | Panels and menus |
| `primary` | Main buttons and focus |
| `muted`, `muted-foreground` | Quiet fills and small text |
| `chart-1` | The coral accent, also "in progress" |
| `success` / `destructive` | Done or active / errors and deletes |
| `project-*` | The colour of a project, through `resolveProjectColor` |

Keep small red text in the normal text colour with a red icon: red on paper is hard to read.

## Type and shape
- Ovo for the interface, Young Serif for headings, Merriweather for notes and numbers. Never bold Ovo or Young Serif.
- Rounded corners, soft shadows, 4px steps.

## Pages
- `PageHeader`, then the content. One main button, at the top right.
- **List:** `SummaryStats`, then `DirectoryTable` with search and filters, 20 rows a page. Row actions in `RowActionsMenu`.
- **Detail:** header, `UnderlineTabs`, main column and a side column.
- **Form:** a dialog. Delete stands apart on the left.
- **Loading, error, empty:** see [RULES](../RULES.md#loading-error-and-empty-the-same-everywhere).
- 3D pictures only on sign-in, empty, error and sidebar areas.

## Chat and meetings
- Own messages on the right, the other person's on the left. Enter sends, Shift+Enter adds a line.
- The Activities tabs stay in the same place on every tab.
- A meeting has three steps: camera check, call, and after the call. A blocked camera never stops someone from joining.

## Motion
- `Reveal` for entrances, `BlurIn` on the website. Nothing moves when the device asks for reduced motion.

## Website
- Page texts in `constants/site/`. No invented people, reviews or user counts.

## Every screen
- Works from 310px wide, in light and dark, with the keyboard. Icon buttons have a label and are easy to tap.

## Logos and icons
- After a change to `public/logo-*-icon.webp`: `bun run icons:generate` makes every icon for web, desktop and mobile.
- After a colour change: `bun run theme:generate`, then `python3 scripts/recolor-logos.py`.
- The share picture: `bun run share-card`.
