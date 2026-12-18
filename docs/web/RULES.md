# Rules — DayFlow (web)

For every change in `apps/web/client` and `apps/web/server`, on top of the shared [RULES](../RULES.md). Structure: [ARCHITECTURE](./ARCHITECTURE.md) · Look: [DESIGN](./DESIGN.md).

## Files and naming
- 120-line exemptions: shadcn primitives in `src/components/ui/`, generated files (`shared/brand/theme.css`, `apps/mobile/lib/constants/brand_manifest.dart`, `src-tauri/gen/`). Any other exemption is listed here with its reason.
- Components and pages `PascalCase.jsx`, default export, one per file, named after the file; hooks `useThing.js`; services `<domain>Service.js`; utilities descriptive `camelCase.js`; constants `SCREAMING_SNAKE_CASE`; folders and route segments `kebab-case`; database columns `snake_case` as stored. Import with `@/`.

## Structure
- `page` → `service` → Express → Postgres, through TanStack Query. The client talks only to our own server, never to Supabase or the database. The mobile app uses the same server, so an API change must fit both.
- **Every function in `services/` has the same shape:** one `axios({ url, method, data })` call with an entry from `constants/API.js`, then `return res.data`. Forms and dialogs build the `payload` with the API's field names. Anything more (opening a popup, reading a stream) goes in `utils/`. Copy `pages/workspace/RemindersManagementPage.jsx` when adding a page.
- **A page reads top to bottom:** state, `useQuery`, values and small functions, loading and error early returns (or a skeleton inside the page), then one `return`. No hook that hides a whole page, and no shared CRUD hook: the repetition is deliberate.
- **Whoever changes the data owns the `useMutation`:** `XFormDialog` saves, `DeleteXDialog` deletes, a row changes its own status. On success: invalidate the short key from `constants/shared/queryKeys.js`, toast, close. The page only holds which dialog is open (`editing`, `deleting`) and renders it inside `<AnimatePresence>` with a `key`, so it fades out.
- Query keys hold no user id: `AuthProvider` empties the cache when another person signs in, and the route guards start the pages again. So a page needs `useAuth` only when it shows or checks the user.
- Forms keep one `form` object in `useState`, started from `savedForm`. A long form puts its inputs in `XFormFields`.
- A custom hook needs a real reason: a browser API, an animation, an editor, or logic several screens share.
- Folders by kind, then by area, with the same area name everywhere: `components/tasks/`, `services/tasks/`, `utils/tasks/`. What two areas use goes in `shared/`. Wrap shadcn primitives in `components/shared/` instead of editing `components/ui/`.
- Route paths in `constants/routes/`, route trees in `app/routes/` (pages load with `lazy`), image paths in `constants/shared/`. Only `VITE_*` values reach the browser; never put a server secret in one ([.env.example](../../apps/web/client/.env.example)).
- Simplest state that works: server data lives only in TanStack Query, the rest in local state, then a provider only when several screens truly share it. Never keep two copies of state in sync.

## UI
- Follow [DESIGN.md](./DESIGN.md) and keep the visual identity. Every page works on phone, tablet and desktop, in light and dark, and respects `prefers-reduced-motion`. Entrance motion only through `Reveal` (the sign-in demo card and the site's `BlurIn` are the exceptions).
- Loading states are shaped like the screen (`Phantom`, table or chart skeletons), plus empty and error states.
- Confirm every delete with `ConfirmationModal`, naming what goes. Toast after every mutation. Keep submit clickable and toast what is missing (see `TaskFormDialog`); disable controls while saving.
- Unsaved-changes guard on dirty forms. One primary action per page; row actions in `RowActionsMenu`. Icons from `lucide-react`, dates with `date-fns`. Semantic HTML, labelled icon buttons, keyboard access, visible focus.

## Errors and data
- A mutation toasts in `onError`; `lib/queryClient.js` logs every failure. A form's checks are the first lines of its `mutationFn`: `throw new Error("Fill in the required fields.")`, which `onError` shows as a toast. So `onSubmit` only calls `saveMutation.mutate()`, and the unsaved-changes question uses `saveMutation.mutateAsync`. Comment every other empty `catch`.
- Plain JavaScript: `.js`, and `.jsx` for files with JSX. No new `.ts` files. Use API field names exactly as the server returns them, and explain an unclear prop in a comment above the component (`// task: null adds a new task`).
- One plain comment above each step of a page, form or mutation. Elsewhere only a reason, a trap or an unclear prop. Use `{condition && <X />}` for something or nothing, `? :` only to choose between two, never one inside another: start with `let label = "Start"` and change it with `if`.

## Client portal
- Load projects and activities from the `/portal` routes. Activities respect `raised_by` / the `raisedBy` prop. Reuse workspace UI through props, never owner-only hooks that assume `user.id` owns the rows.

## Server
- One file per area. `routes/tasks.js` only maps addresses to functions; `controllers/tasksController.js` holds those functions, each written out in full with plain SQL. No repositories or service layers.
- **Every query is limited to the signed-in user** (`res.locals.userId`), because the server's database login skips RLS. A row that is not theirs answers 404. Activities use the project rules in `projectAccess.js`.
- Values go in as `$1` parameters, never into the SQL text. Check required text with `isFilled`; the database checks the rest, and `index.js` turns its errors into clear messages.
- A request without a body gets an empty one in `index.js`, so read `req.body` directly. Every call to another service has a time limit.
- Only `supabase.js` calls Supabase. Login and account changes are in `controllers/authController.js` and `accountController.js`, with their helpers in `supabaseAuth.js`.
- Live events go out only from a controller, after the row is saved, through `io` in `socket.js`, and only to the ids from `findProjectPeople`. A socket handler checks what it gets inside its `try`: an error outside it stops the server.
- Add an endpoint: the controller function, its line in the route file, its entry in `constants/API.js`, then the service function.

## Done means verified
- In `client`, `bun run lint` and `bun run build` pass, and you have checked phone and desktop, light and dark.
- Demo seed scripts (`server/scripts/seed-*.js`) only ever target the shared demo account.
