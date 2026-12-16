# Rules — DayFlow (web)

For every change in `apps/web` and `supabase/functions`, on top of the shared [RULES](../RULES.md). Structure: [ARCHITECTURE](./ARCHITECTURE.md) · Look: [DESIGN](./DESIGN.md).

## Files and naming
- 120-line exemptions: shadcn primitives in `src/shared/ui/`, generated files (`shared/brand/theme.css`, `apps/mobile/lib/constants/brand_manifest.dart`, `src-tauri/gen/`) and `*.d.ts`. Any other exemption is listed here with its reason.
- Components `PascalCase.tsx`, named export, one per file; hooks `useThing.ts`; services `<domain>Service.ts`; utilities descriptive `camelCase.ts`; constants `SCREAMING_SNAKE_CASE`; folders and route segments `kebab-case`; database columns `snake_case` as stored. Import with `@/`.

## Structure
- `page` → `hook` → `service` → Supabase. Pages compose, hooks hold state and logic, services hold every Supabase call; table and column names only in `services/db.ts`.
- `features/<portal>/<feature>/` holds only the folders it needs. Features do not import other features, except `client-activities` and the app layouts. Shared code goes in `shared/`; wrap shadcn primitives in `shared/components/` instead of editing `shared/ui/`.
- Routes in `src/app/constants/` (lazy pages via `lazyRoutePage`), image paths in `src/shared/constants/`. Only `VITE_*` values reach the browser; never put a server secret in one ([.env.example](../../apps/web/.env.example)).
- Simplest state that works: local state, then a provider only when several screens truly share it. Never keep two copies of state in sync.

## UI
- Follow [DESIGN.md](./DESIGN.md) and keep the visual identity. Every page works on phone, tablet and desktop, in light and dark, and respects `prefers-reduced-motion`. Entrance motion only through `Reveal` (the sign-in demo card and the site's `BlurIn` are the exceptions).
- Loading states are shaped like the screen (`Phantom`, table or chart skeletons), plus empty and error states.
- Confirm every delete with `ConfirmationModal`, naming what goes. Toast after every mutation. Keep submit clickable and toast what is missing (shared dialogs use `useDialogForm`); disable controls while saving.
- Unsaved-changes guard on dirty forms. One primary action per page; row actions in `RowActionsMenu`. Icons from `lucide-react`, dates with `date-fns`. Semantic HTML, labelled icon buttons, keyboard access, visible focus.

## Errors and types
- Save functions toast, log and rethrow (the unsaved-changes modal needs the rejection); form submit handlers then end with `.catch(() => undefined)`. Comment every other empty `catch`.
- Strict TypeScript, never `any`, no needless `as`. A component's props type lives in its file; shared types in the feature's `types/` or `src/shared/types/`.

## Client portal
- Load projects with `fetch_client_portal_projects()`. Activities respect `raised_by` / `forClientPortal`. Reuse workspace UI through props, never owner-only hooks that assume `user.id` owns the rows.

## Done means verified
- `bun run lint`, `bun run typecheck` and `bun run build` pass, and you have checked phone and desktop, light and dark.
- Demo seed scripts (`scripts/seed-*.ts`) only ever target the shared demo account.
