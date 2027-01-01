# Design (web)

Warm paper, charcoal, one orange accent, serif type. Calm and easy to read. The same look as the [mobile app](../mobile/DESIGN.md), in a desktop layout: when they differ, mobile is right.

## Colours

From [theme.json](../../shared/brand/theme.json), used as classes such as `bg-card`. No hex values in components.

| Class | Use |
|-------|-----|
| `background`, `foreground` | Page and text |
| `card` | Panels, dialogs and the filter bar. In dark mode the page is the darkest black and cards are one step lighter |
| `primary` | Charcoal: Save and other buttons, the open page in the sidebar, focus |
| `brand`, `brand-foreground` | Orange: the one main action of a page, the chosen day, a switch that is on, own messages, the avatar |
| `brand-text` | Small orange text and lines: links, the box to tick, an icon that needs you |
| `brand-soft` | Only behind a small label (`SoftChip`) |
| `muted`, `muted-foreground` | Quiet fills and small text |
| `chart-1` | Orange in charts and on the website |
| `bg-brand-gradient`, `text-brand-gradient` | Orange to amber. Only on large words and thin shapes: the greeting name, a running timer, the open tab, a switch that is on, the thread in the banner (`BannerGlowLine`). Never behind small text |
| `bg-brand-face` | The shading of the main button, flat: the chosen day and the unread count. No shadow, because it is not a button |
| `--brand-glow` | Only on thin lines: the thread in the banner and the line of the main chart. Never around a filled orange shape |
| `success` / `destructive` | Done or active / errors and deletes |
| `color_hex` | The colour of a project or a client, from the 12 in `avatarColors.js`, through `avatarStyle`. Charcoal is `primary` |

About 60% paper, 30% cards and charcoal, 10% orange. A colour always means something: orange needs you or is the main action, green is done or active, a project's own colour belongs to that project. Nothing is coloured for decoration.

Keep small red text in the normal text colour with a red icon: red on paper is hard to read.

## Type and shape
- Ovo for the interface, Young Serif for headings, Merriweather for notes and numbers. Never bold Ovo or Young Serif.
- Rounded corners, soft shadows, 4px steps.

## Pages
- **Behind every page** of both portals: one still drawing of soft waves (`PageWaves`), the same shape as in the banner. Nothing moves there, so the text stays easy to read. The sidebar, the header and panels (`panelClassName`) are nearly solid cards over it, with the same gap between them. Their border catches a little light at two corners (`card-shine`) and they lift slightly off the page (`shadow-card`). Both modes share the classes: only the `shine` and `card` tokens differ.
- `PageHeader`, then the content: the title on a card with faint waves (`BannerWaves`). One main button (`variant="brand"`), at the top right. Other buttons are `default` or `outline`. All are slightly raised (`styles/buttons.css`), except `ghost` and `link`. `outline` and `secondary` are nearly flat, also when they open a menu (`btn-3d-popup`).
- **Icons on cards** sit in an `IconTile`, with a tone: neutral, `brand` or `success`. A project is a folder in a circle of its colour (`ProjectChip`).
- **Drawings** (`components/shared/BackgroundArt.jsx`, SVGs in `public/images/dayflow/art/`) are faint waves that take their colour from the theme: `PageWaves` behind the page, `BannerWaves` in the banner and the sidebar card, `BannerGlowLine` along the bottom of the banner, `PanelWaves` along the bottom of tables and the calendar, `AssistantBackground` behind the assistant. Other cards have no drawing.
- **List:** `DataTable` with search and filters, 20 rows a page. Row actions in `RowActionsMenu`.
- **Projects and clients:** as on mobile. The banner sums them up beside a stack of their circles, then one card with tabs and two-line rows. On wide screens the ones that changed last stand beside it, so rows stay short. The project numbers are in Analytics.
- **Detail:** header, `UnderlineTabs`, main column and a side column. A project has no header: its Project Details card holds the name, the actions and the facts.
- **Form:** a dialog. Delete stands apart on the left.
- **Loading, error, empty:** see [RULES](../RULES.md#loading-error-and-empty-the-same-everywhere).
- 3D pictures only on sign-in, empty, error and sidebar areas.

## Chat
- Own messages on the right, the other person's on the left. Enter sends, Shift+Enter adds a line.
- The Activities tabs stay in the same place on every tab.

## Motion
- The window opener plays once, when a portal first opens, the same as on mobile: the logo springs in, a line runs across, an orange ring closes around it (`AnimatedLogo`) and the shutters slide apart. Between pages it is off, unless someone turns on "Page transitions" in Settings.
- **Switching tabs:** the mark of the selected tab slides to the new one (`SlidingTabIndicator`), everywhere at the same speed: 250 ms, as on mobile. What the tab shows then comes in softly (`TabFadeIn`, 400 ms).
- `FadeIn` for entrances, `BlurIn` on the website. Nothing moves when the device asks for reduced motion.

## Website
- Page texts in `constants/site/`. No invented people, reviews or user counts.

## Every screen
- Works from 310px wide, in light and dark, with the keyboard. Icon buttons have a label and are easy to tap.

## Logos and icons
- Every icon for web, desktop and mobile comes from two files: `public/logo-light-icon.webp` and `public/logo-dark-icon.webp` (1024 x 1024). Change only those, then run `bun run icons:generate`.
- The weight of the D, the F and the tick: change `scripts/logo_outlines.py`, then run `python3 scripts/draw-logo-letters.py`, `bun run icons:generate` and `bun run share-card`.
- After a colour change: `bun run theme:generate`, then `python3 scripts/recolor-logos.py`.
- The share picture: `bun run share-card`.
