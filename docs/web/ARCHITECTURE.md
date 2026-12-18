# Architecture — DayFlow (web)

Vite SPA plus the Tauri desktop shell. Both talk straight to Supabase; the only server code is the `assistant` Edge Function.

Shared product and data: [PRD](../PRD.md) · [DATABASE](../DATABASE.md) · [RULES](../RULES.md).

## System

```text
Web (Vite + React) ─┐
Desktop (Tauri) ────┼──► one Supabase project: Auth · Postgres · RLS
Mobile (Flutter) ───┘
```

No sync service. **RLS is the access contract.** Apps do not change the database.

## Stack

Majors from `apps/web/package.json`:

| Area | Choice |
|------|--------|
| Build / language | Vite 8, TypeScript 6, ESLint 10, Bun |
| UI | React 19, React Router 7, Tailwind CSS 4 (`@tailwindcss/vite`), shadcn/ui on `radix-ui` 1, `class-variance-authority`, `tw-animate-css` |
| Fonts | `@fontsource/ovo`, `young-serif`, `merriweather` |
| Motion | framer-motion 14, `@aejkatappaja/phantom-ui` (loading skeletons), Embla carousel 8 (site) |
| Data and widgets | `@supabase/supabase-js` 2, `@tanstack/react-query` 5, recharts 3, `@dnd-kit` (core 6, sortable 10), date-fns 4, `react-day-picker` 10, sonner 2, next-themes 0.4, lucide-react |
| Note editor | Tiptap 3 (`@tiptap/react`, `starter-kit`, `extension-image`, `extensions`, `markdown`, `pm`), `@floating-ui/dom`; loaded only with the note page |
| Desktop | Tauri 2.11 (`@tauri-apps/api`, deep-link and opener plugins) |

Web version `0.2.0`; desktop version `0.1.17` (`src-tauri/tauri.conf.json`).

## Portals

| Portal | Base | Guards | Layout |
|--------|------|--------|--------|
| Workspace | `/workspace` | `PublicRoute` / `ProtectedRoute` | `AppLayout` |
| Client portal | `/client-portal` | `ClientPublicRoute` / `ClientProtectedRoute` | `ClientAppLayout` |
| Website | `/`, `/features`, `/how-it-works`, `/about`, `/contact` | none | `SiteLayout` |

Both app layouts share `AppShellLayout` (header, sidebar, main). Routes: `src/app/router.tsx` composes one tree per portal from `src/app/routes/`.

## Folders

```text
apps/web/src/
  app/          App, router, routes/ (one tree per portal)
  pages/        one file per route: workspace/, client/, site/, auth/
  components/   one folder per area (dashboard/, tasks/, projects/, notes/, clients/,
                client-activities/, …), plus shared/, layout/, site/ and ui/ (shadcn)
  hooks/        only hooks with a real reason, by area
  services/     every Supabase call, by area; supabase/ holds the client and db names
  types/ constants/ utils/   by area, same names
  providers/    auth, theme, client portal, unsaved changes
  lib/          queryClient, cn, entrance motion
  styles/       CSS imported by index.css: theme transition, assistant, site
apps/web/src-tauri/    desktop shell
brand_manifest.ts     brand copy (repo root, single source)
shared/brand/          theme.json + generated theme.css (repo root)
```

## Data flow

1. **Reads:** a page calls `useQuery` with a key from `constants/shared/queryKeys.ts` and a function from `services/`. Components on one page that use the same key share one request. Opening a page always fetches again, with its skeleton (`app/router.tsx`).
2. **Writes:** the component that changes data has its own `useMutation`, then invalidates the short key (such as `QUERY_KEYS.PROJECTS`), which refreshes every list and page showing it. Drag-and-drop and ticking a todo show the change at once, then reload.
3. Column names only in `services/supabase/db.ts`. The planned Express backend only has to replace what is inside `services/`.

`components/client-activities/` is shared by both portals (`raisedBy` prop).

## State

Server data lives in TanStack Query (`lib/queryClient.ts`), cleared on sign-out. Cross-cutting state lives in `providers/`: theme (`next-themes`, key `DF-theme`), auth session, client portal, unsaved-changes guard. User settings are a query (`useUserSettings`) with a copy in `localStorage`. The assistant chat is kept in `sessionStorage` per user.

## Config

| Item | Where |
|------|-------|
| Env | `apps/web/.env`: `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`; optional `VITE_APP_ORIGIN` (desktop OAuth bridge). Seed scripts only: `SEED_EMAIL` (or `EMAIL`), `SEED_PASSWORD` (or `PASSWORD`), optional `SEED_YEAR`, `SEED_MONTH`. Edge Function: `GEMINI_API_KEY` (own secret); `SUPABASE_URL`, `SUPABASE_ANON_KEY` come from Supabase |
| Seeds | `bun run seed:present-month-tasks` — demo-account tasks for the current month (or `SEED_YEAR` / `SEED_MONTH`), ~85–90% done, rest missed / in progress. Helpers in `scripts/seed-tasks/`. |
| Assistant | `supabase/functions/assistant` — `GEMINI_API_KEY` in `supabase/functions/.env`; model fixed to `gemini-3.5-flash-lite` |
| Hosting | https://dayflow-web-version.vercel.app · Desktop: https://github.com/farhan-6710/dayflow/releases |
| Demo account | Shared public account; credentials live in `src/constants/auth/demoAccount.ts` and show on the login screen |
| Brand | `src/constants/brand/brandManifest.ts` imports `brand_manifest.ts` from the repo root; `vite.config.ts` fills every `%BRAND_*%` placeholder in `index.html` (title, meta, Open Graph, icons, JSON-LD) |
| SEO / sharing | See the table below |

### SEO and sharing

Static `index.html` only (WhatsApp and most crawlers do not run JS). Copy and URLs come from `brand_manifest.ts` (`siteUrl`, `seo.*`, `logo.*`). `siteUrl` is the Vercel URL above (also the desktop OAuth bridge origin when `VITE_APP_ORIGIN` is unset, via `BRAND_SITE_URL`); change it when a custom domain goes live, and update the same URL in `public/robots.txt` and `public/sitemap.xml`.

| Piece | Where |
|-------|-------|
| Title, description, canonical, theme-color | `index.html`, filled from `seo` |
| Open Graph + Twitter `summary_large_image` | `index.html`; image is an absolute URL built from `siteUrl` + `seo.image.url` |
| JSON-LD (`WebApplication`) | built in `vite.config.ts`, injected at `%BRAND_JSON_LD%` |
| Share card | `public/share-card.jpg`, 1200×630, from `scripts/share-card/card.html` |
| Icons | `public/favicon-{light,dark}.png` (media-query links), `apple-touch-icon.png`, `favicon*.ico` |
| Crawlers | `public/robots.txt` (private areas disallowed), `public/sitemap.xml` (public site pages) |

Regenerate the share card: `bun run share-card` (needs Google Chrome and Pillow; fonts come from `node_modules`). Regenerate every logo icon (favicons, apple-touch, desktop, mobile): `bun run icons:generate` (needs Pillow).

### Auth redirect paths

On the Supabase Auth allow list. `<origin>` is the live site, or `http://localhost:5173` in dev.

| Path / URL | Purpose |
|------------|---------|
| `<origin>/auth/oauth-callback` | Google OAuth popup (`?next=`) |
| `<origin>/auth/desktop-oauth-bridge` | Browser → desktop handoff |
| `dayflow://auth/callback` | Desktop deep link |
| `<origin>/workspace/auth?form-type=reset-password` | Password reset |
| `<origin>/workspace/dashboard` | Default after sign-in |

Google is the only OAuth provider.

### Deploy (web)

Push to the connected git branch; Vercel rebuilds automatically. Live site: https://dayflow-web-version.vercel.app/

- Project root directory: `apps/web` (`vercel.json` sets Bun build, `dist` output and the SPA rewrite).
- Env on Vercel: `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_APP_ORIGIN` (`https://dayflow-web-version.vercel.app`).
- Add that origin’s auth redirect paths to the Supabase allow list. Keep the desktop bridge page live for released desktop builds.

### Desktop (Tauri)

Needs Rust and Xcode CLT. From `apps/web`:

```bash
bun run tauri:dev
bun run tauri:build
```

Output: `src-tauri/target/release/bundle/`. Config: `src-tauri/tauri.conf.json`. Install notes: [README](../../README.md).

## Assistant (Flowy)

Floating control (⌘J) → `components/assistant/` and `hooks/assistant/`. The name comes from `assistant.name` in `brand_manifest.ts` (`BRAND_ASSISTANT_NAME`); the Edge Function repeats it in `supabase/functions/assistant/assistantInstructions.ts`, so change both together. Edge Function holds the key and tool declarations; the browser runs tools through normal services (RLS applies). Chat streams as NDJSON; session kept in `sessionStorage` per user.
