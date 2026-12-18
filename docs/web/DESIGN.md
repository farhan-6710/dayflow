# Design — DayFlow (web)

Warm paper surfaces, charcoal primary, one coral accent, serif-forward type. Calm and readable.

## Principles

- Calm over loud: paper surfaces, one accent, restrained motion.
- Semantic tokens everywhere; the theme file is the only place hex values live.
- Every data screen has loading, empty and error states, in both themes, down to 310px.
- Illustration is sample data, never an invented claim (no fake people, reviews or user counts).

**Tokens:** [theme.json](../../shared/brand/theme.json) is the source of truth. In `apps/web/client`, `bun run theme:generate` writes `shared/brand/theme.css` (imported by `src/index.css`). Never edit generated files or hard-code token values; `bun run build` fails if they are stale.

Shared rules: [docs/RULES.md](../RULES.md). Conventions: [RULES.md](./RULES.md).

## Rules

- Semantic classes only (`bg-background`, `bg-card`, `text-muted-foreground`, …). No hex in components except a project’s `color_hex` from the DB.
- Dark mode: `.dark` via next-themes. Check every screen in both themes.
- Sidebar uses `sidebar-*`. Charts use `chart-1…5`.
- Project colours: the stored `color_hex` is a key. `resolveProjectColor` (`constants/projects/projectColors.js`) maps it to the nearest `project-*` token (light + dark in theme.json), greys to `project-slate`. `ProjectChip` shows the project's initials in that colour, with a tinted border, on a `card` surface. Never rewrite `color_hex` in the DB to restyle.

## Colour tokens

Values from `shared/brand/theme.json`. Dark mode is the `.dark` class.

| Token | Light | Dark | Role |
|-------|-------|------|------|
| `background` | `#e9e4d8` | `#141414` | Page |
| `foreground` | `#1e1e1e` | `#e8e3da` | Text |
| `card` / `popover` | `#f4efe4` | `#1c1c1c` | Surfaces |
| `primary` | `#2e2e2e` | `#d1cfc0` | Charcoal CTA, focus ring |
| `secondary` | `#d8d2c4` | `#222222` | Quiet fills |
| `muted` / `muted-foreground` | `#cfc8b8` / `#5e5a52` | `#2a2a2a` / `#8e8a83` | Chrome, secondary text |
| `accent` | `#e6e4d7` | `#363636` | Hover fills |
| `border` / `input` | `#d2cbbb` | `#2c2c2c` | Lines |
| `chart-1` | `#f26a4b` | `#f26a4b` | The coral accent |
| `chart-2…5` | `#1e1e1e` `#5e5a52` `#a89f8f` `#cfc8b8` | `#d9cfc2` `#8e8a83` `#5c5a56` `#3b3b3b` | Chart series |
| `success` | `#21763c` | `#3a714b` | Done / active |
| `destructive` | `#dc2626` | `#ef4444` | Errors, deletes |
| `insight-up` / `insight-down` (+ `-bg`, `-border`) | greens / reds on tinted fills | same, darker fills | Weekly insights |
| `sidebar-*` | follow `card` / `primary` | follow `card` / `primary` | Sidebar |
| `project-*` | tangerine `#cf7a45`, rust, blue, emerald, violet, rose, amber, slate | lighter variants | Project colour chips |

## Type

| Token | Font | Use |
|-------|------|-----|
| `font-sans` | Ovo | UI |
| `font-heading` | Young Serif | `h1` / `h2` |
| `font-serif` | Merriweather | Notes and long text |
| `font-mono` | Merriweather | Timer / numbers — add `tabular-nums` |

Ovo and Young Serif are single-weight — never `font-bold` them. Loaded in `src/index.css` from `@fontsource` (Ovo 400, Young Serif 400, Merriweather 400 and 700). `h1` / `h2` use `--font-heading` at weight 400. Base tracking `0.01em`.

## Shape

- Radius: `--radius` is `1rem` (`theme.json`). `rounded-lg` default, `rounded-xl` for large panels.
- Shadows: soft, offset 4px / blur 10px in light (6px / 15px in dark); `shadow-sm` / `shadow-md` / `shadow-lg`.
- 4px spacing grid (`0.25rem`). Page gutter 16px phone, 24px+ desktop.

## Status colours

| State | Token |
|-------|-------|
| To do / pending | `muted` |
| In progress | `chart-1` |
| Done / active | `success` |
| Missed / destructive | `destructive` |

`destructive` fails AA as small text on paper — use it for icons/fills; keep small labels in foreground with a red icon.

## Layout patterns

- **Shell:** collapsible sidebar (sheet on small screens), header, scrollable main.
- **Header:** breadcrumbs, search, theme, bell, user pill. Phone breadcrumbs sit above the page.
- **Page:** `PageHeader` then content. One primary action, top right.
- **Lists:** `SummaryStats` → toolbar (search + status tabs) → `DirectoryTable` → `TablePagination` (20 rows, `LIST_PAGE_SIZE`). Cards on phones. Row actions only in `RowActionsMenu`. Project and client rows carry a running number.
- **Stats:** `StatsCards` on dashboard/analytics; compact `SummaryStats` on list/detail.
- **Detail:** chip + meta, section `UnderlineTabs` on the divider line, work column + 22rem rail (project detail: details and activities in the work column, notes and links in a 24rem rail). `DetailsPanel` has two layouts: `list` (value beside the label) for rails, and `split` (label at the left edge, value right-aligned) for a wide card such as Project Details. Tabs hide sections (stay mounted).
- **Calendar:** Month / Week / Day; hour grid `TIMELINE_START_HOUR`–`TIMELINE_END_HOUR`; tasks default 60 minutes; no-time row.
- **Reminders:** cards (not a table), two columns from 640px.
- **3D art:** auth, empty states, sidebar quick action, error pages — never in stat cards or page headers.
- **Forms:** dialogs + unsaved-changes guard.

## Chat and video meetings

Same look and flow in both portals.

- **Activities** has three tabs: Tasks, Meetings, Chat. The title and the New button share one row of fixed height, with the tabs on their own line below. Chat has no New button, its message box is the action, and the tabs still do not move.
- **Chat:** one conversation per project. Own messages sit right on `primary`, the other person's left on `background`, each with its time and "Edited" when changed. The three dots beside a message hold six reactions, Copy, and Edit and Delete for own ones. Reactions show under the message. New messages slide in. The list opens at the newest message. Enter sends, Shift+Enter adds a line. Where several projects are shown (client page, client dashboard), a project select sits above the chat. A short line says when live updates are paused.
- **Meetings:** every open meeting row has a **Join** button. It opens `/meet/<meeting id>`, the same link for both people.
- **Meeting page**, full screen without the app shell, three steps:
  1. **Check:** camera preview (not mirrored, so you see what the other person sees), microphone and camera buttons, Copy link, and one primary action, Join now. A blocked or missing device is explained and never stops you from joining.
  2. **Call:** the other person fills the screen, you are a small picture in the corner. Three controls at the bottom: microphone, camera, leave. With a camera off, the person's initials show. One line says what is happening: waiting, connecting, reconnecting.
  3. **After:** Rejoin, or back to the project.

## Feedback

Every data screen: `Phantom` / `TableSkeleton` / `ChartSkeleton`, `EmptyState`, `ErrorBanner`. Toasts on mutations; `ConfirmationModal` on deletes. Works down to 310px. Render `Phantom` only while loading.

## Motion

Entrance only through `Reveal` (+ `entranceMotion.js`). Route shutter / opener follow the "Page transitions" setting. Skip under reduced motion and when a form is dirty. Website uses its own `BlurIn` (deliberate exception). Theme switch reveals the new theme as a growing circle from the toggle (View Transitions API, keyframes in `index.css`); sidebar collapse is eased; the assistant streams text in with animated rich text.

## Website

`pages/site/` and `components/site/` — marketing pages in DayFlow tokens. Name, tagline and descriptions come from `brand_manifest.js`; page copy lives in `constants/site/`. No invented people, reviews or user counts. Faux UI is illustration sample data, not product claims.

## Brand assets

Share card (`public/share-card.jpg`): cream tile, DayFlow wordmark, Young Serif headline with the coral accent word, Ovo supporting line, domain strip, and the real dashboard screenshot in a tilted browser frame as the signature visual. Source `scripts/share-card/card.html`, built by `bun run share-card`. Logo icons all come from `public/logo-{light,dark}-icon.webp`, keeping their framing (the mark sits slightly right of the box centre on purpose): `favicon-{light,dark}.png` (192px) and `favicon*.ico` (16/32/48) zoom in 8% from every side; `apple-touch-icon.png` (180px) and the mobile app icons put the light mark on cream; the desktop icons put it on a rounded cream tile; the Android notification icon (`drawable-*/ic_stat_dayflow.png`) is the mark alone in white, trimmed to its outline.

Logos/favicons in `apps/web/client/public/`. After theme colour changes: `theme:generate` → `scripts/recolor-logos.py` (rewrites the masters and webps, then runs `bun run icons:generate`). After editing the logo art alone: `bun run icons:generate`. WebP icons/illustrations under `public/images/dayflow/`; paths in `constants/shared/dayflowImages.js`.

## Accessibility

Visible focus ring, labelled icon buttons, keyboard drag-and-drop, ≥40px touch targets, WCAG AA in both themes.
