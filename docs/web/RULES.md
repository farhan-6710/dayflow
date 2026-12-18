# Rules — DayFlow (web)

For every change in `apps/web` and `supabase/functions`, on top of the shared [RULES](../RULES.md). Structure: [ARCHITECTURE](./ARCHITECTURE.md) · Look: [DESIGN](./DESIGN.md).

## Files and naming
- 120-line exemptions: shadcn primitives in `src/components/ui/`, generated files (`shared/brand/theme.css`, `apps/mobile/lib/constants/brand_manifest.dart`, `src-tauri/gen/`) and `*.d.ts`. Any other exemption is listed here with its reason.
- Components and pages `PascalCase.tsx`, default export, one per file, named after the file; hooks `useThing.ts`; services `<domain>Service.ts`; utilities descriptive `camelCase.ts`; constants `SCREAMING_SNAKE_CASE`; folders and route segments `kebab-case`; database columns `snake_case` as stored. Import with `@/`.

## Structure
- `page` → `service` → Supabase, through TanStack Query. Services hold every Supabase call and throw on failure; table and column names only in `services/supabase/db.ts`. Copy `pages/workspace/RemindersManagementPage.tsx` when adding a page.
- **A page reads top to bottom:** state, `useQuery`, values and small functions, loading and error early returns (or a skeleton inside the page), then one `return`. No hook that hides a whole page, and no shared CRUD hook: the repetition is deliberate.
- **Whoever changes the data owns the `useMutation`:** `XFormDialog` saves, `DeleteXDialog` deletes, a row changes its own status. On success: invalidate the short key from `constants/shared/queryKeys.ts`, toast, close. The page only holds which dialog is open (`editing`, `deleting`) and renders it inside `<AnimatePresence>` with a `key`, so it fades out.
- Forms keep one `form` object in `useState`, started from `savedForm`. A long form puts its inputs in `XFormFields`.
- A custom hook needs a real reason: a browser API, an animation, an editor, or logic several screens share.
- Folders by kind, then by area, with the same area name everywhere: `components/tasks/`, `services/tasks/`, `types/tasks/`, `utils/tasks/`. What two areas use goes in `shared/`. Wrap shadcn primitives in `components/shared/` instead of editing `components/ui/`.
- Route paths in `constants/routes/`, route trees in `app/routes/` (pages load with `lazy`), image paths in `constants/shared/`. Only `VITE_*` values reach the browser; never put a server secret in one ([.env.example](../../apps/web/.env.example)).
- Simplest state that works: server data lives only in TanStack Query, the rest in local state, then a provider only when several screens truly share it. Never keep two copies of state in sync.

## UI
- Follow [DESIGN.md](./DESIGN.md) and keep the visual identity. Every page works on phone, tablet and desktop, in light and dark, and respects `prefers-reduced-motion`. Entrance motion only through `Reveal` (the sign-in demo card and the site's `BlurIn` are the exceptions).
- Loading states are shaped like the screen (`Phantom`, table or chart skeletons), plus empty and error states.
- Confirm every delete with `ConfirmationModal`, naming what goes. Toast after every mutation. Keep submit clickable and toast what is missing (see `TaskFormDialog`); disable controls while saving.
- Unsaved-changes guard on dirty forms. One primary action per page; row actions in `RowActionsMenu`. Icons from `lucide-react`, dates with `date-fns`. Semantic HTML, labelled icon buttons, keyboard access, visible focus.

## Errors and types
- A mutation toasts in `onError`; `lib/queryClient.ts` logs every failure. A form's `save` rethrows (the unsaved-changes modal needs the rejection); submit handlers end with `.catch(() => undefined)`. Comment every other empty `catch`.
- Strict TypeScript, never `any`, no needless `as`. A component's props type lives in its file; data types in `types/<area>/`.
- One plain comment above each step of a page, form or mutation. Elsewhere only a reason, a trap or an unclear prop. Use `{condition && <X />}` for something or nothing, `? :` only to choose between two.

## Client portal
- Load projects with `fetch_client_portal_projects()`. Activities respect `raised_by` / the `raisedBy` prop. Reuse workspace UI through props, never owner-only hooks that assume `user.id` owns the rows.

## Done means verified
- `bun run lint`, `bun run typecheck` and `bun run build` pass, and you have checked phone and desktop, light and dark.
- Demo seed scripts (`scripts/seed-*.ts`) only ever target the shared demo account.
