# Design (web)

Warm paper, charcoal, one coral accent, serif type. Calm and easy to read. The same look as the [mobile app](../mobile/DESIGN.md), in a desktop layout: when they differ, mobile is right.

## Colours

From [theme.json](../../shared/brand/theme.json), used as classes such as `bg-card`. No hex values in components.

| Class | Use |
|-------|-----|
| `background`, `foreground` | Page and text |
| `card`, `popover` | Panels and menus |
| `primary` | Charcoal: Save and other buttons, the open page in the sidebar, focus |
| `brand`, `brand-foreground` | Coral: the one main action of a page, the chosen day, a switch that is on, own messages, the avatar |
| `brand-text` | Small coral text and lines: links, the box to tick, an icon that needs you |
| `brand-soft` | Only behind a small label (`SoftChip`) |
| `muted`, `muted-foreground` | Quiet fills and small text |
| `chart-1` | Coral in charts and on the website |
| `success` / `destructive` | Done or active / errors and deletes |
| `project-*` | The colour of a project, through `resolveProjectColor` |

About 60% paper, 30% cards and charcoal, 10% coral. A colour always means something: coral needs you or is the main action, green is done or active, a project's own colour belongs to that project. Nothing is coloured for decoration.

Keep small red text in the normal text colour with a red icon: red on paper is hard to read.

## Type and shape
- Ovo for the interface, Young Serif for headings, Merriweather for notes and numbers. Never bold Ovo or Young Serif.
- Rounded corners, soft shadows, 4px steps.

## Pages
- `PageHeader`, then the content: the title on a card with faint waves (`BannerArt`). One main button (`variant="brand"`), at the top right. Other buttons are `default` or `outline`.
- **Icons on cards** sit in an `IconTile`, with a tone: neutral, `brand` or `success`. A project is a folder in a circle of its colour (`ProjectChip`).
- **Drawings** (`components/shared/Art.jsx`, SVGs in `public/images/dayflow/art/`) are faint and take their colour from the theme:
  - `CardArt` shows what a panel is about, at the right of its heading. Leave it out when filters fill that corner.
  - `StatArt` is the shape behind a number, in the colour of its icon: a rising line for a total, rings for done or active, bars for open work, dots for a group.
  - `PanelWaves` runs along the bottom of tables and the calendar.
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
