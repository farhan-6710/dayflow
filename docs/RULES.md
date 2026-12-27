# Rules

For every change, in every app. When two options work, take the simpler one.

## Simple first
- **KISS:** the easiest solution that works, that a beginner can read from top to bottom.
- **YAGNI:** build only what is needed now. No "maybe later" options, props or helpers.
- **KISS and YAGNI beat DRY.** Repeating a few clear lines is better than a shared abstraction.
- No extra layers: no repositories, base classes, factories, wrappers or generic CRUD hooks.
- Follow the pattern that is already there. Same problem, same solution, everywhere.
- One function does one job. Return early instead of nesting.
- **Name things after what the user sees or does,** not how the code works inside: `Sidebar`, `HeaderSearch`, `useWarnBeforeLeaving`, `hasUnsavedChanges`. No `registry`, `shell`, `dirty` or `faux`. The same thing has the same name on web and mobile.
- A small part, constant or helper that only one file uses stays in that file. It gets its own file when a second one needs it, or when the file grows too long.
- Files stay under 120 lines (not `components/ui/`, generated files and test data).
- Delete unused code, files and images at once. Git keeps the history.

## Comments
- One short line above each step that needs it, in plain words: `// Fetch the tasks using the tasks API`.
- One line above a component: what it shows on the screen. Explain a prop only when its name does not.
- Say what happens or why. Never repeat the code.

## Web client
- The flow is always: page → `useQuery` / `useMutation` → function in `services/` → our API.
- Every service function is one `axios` call with an entry from `constants/API.js`, then `return res.data`.
- A page reads in order: state, queries, small functions, loading and error, then one `return`.
- The component that changes data owns its `useMutation`: `XFormDialog` saves, `DeleteXDialog` deletes.
- **Ask only for what the screen shows.** Filter, count and limit in the database, never by loading a whole list first.
- Server data lives only in TanStack Query. Use `useState` for the rest. No copies of the same state.
- Write a custom hook only for a browser API, an animation, or logic that several screens use.
- Names: `PascalCase.jsx` components, `useThing.js` hooks, `thingsService.js` services, `kebab-case` folders.
- Logic with edge cases (dates, counts, links, order) gets a small Vitest test in `test/`, named after what it covers. The test name says the rule in plain words.
- Colours only from the theme. Every page works on phone and desktop, in light and dark.

## Loading, error and empty: the same everywhere
- **Loading:** `isPending` shows a skeleton in the shape of the page.
- **Error:** `isError` shows `ErrorBanner` with "Try again". After `isLoadingError`, hide the content: never show "0" or "nothing here" for data that did not load.
- **Empty:** loaded, but no rows: `EmptyState` says what to do next.
- **Saving:** `isPending` disables the button or menu and shows a spinner.
- **Saved:** a toast, then `invalidateQueries`, then close the dialog.
- **Failed:** `onError: (error) => showToast("error", error.message)`. The message comes from the server.
- Ask with `ConfirmationModal` before every delete. Ask before leaving a form with unsaved changes.

## Server
- `routes/x.js` lists the addresses. `controllers/xController.js` holds the functions, with plain SQL.
- **The server decides every rule** and answers `{ error: "clear message" }`. A form only checks that required fields are filled.
- Every query is limited to the signed-in user (`res.locals.userId`). A row of someone else is a 404.
- Values go in as `$1`, never inside the SQL text.
- **Name an endpoint and its keys after the labels on the screen:** the Activity snapshot card has `/activity-snapshot` with `open_client_tasks`, not `/open-count` with `tasks`.
- New endpoint: controller, route, `constants/API.js`, service. Web and mobile both use it, so keep both working.

## Database
- Change it only when the owner asks, by changing the files in `scripts/migrations/` and a separate script for the live database ([how](./DATABASE.md#change-the-database)).
- Plain tables, few columns. Add a trigger, function or index only when something needs it now.

## Mobile
- The flow is: screen → `Query` → function in `lib/services/` → our API. Every service function is one request to `api`.
- Several screens show it: a `Query` in `AppData`. One page shows it: a `Query` in that page. Show it with `LoadView`.
- After a save, call `load()` on the query. For tasks, call `AppData.loadTasks()`. Forms save themselves in a `SheetForm`, everything else with `saveWithToast`.
- Keep `build` shallow: deeper parts go in a small `_part()` method. A title with a line under it is `TitleAndNote`.
- Flutter built-ins before packages. `setState` and `Query` are enough. Open a screen with `Navigator.push`.
- Data classes never change. They read and write their own JSON. Check `context.mounted` after `await`.
- `snake_case` files, `package:dayflow/` imports, and Material from `package:material_ui/`.
- The loading, error, empty and toast rules above are the same here. A new API call also goes in `test/fake_server.dart`.

## One source
- Brand name and texts: `brand_manifest.js`. Then run `bun run brand:generate` in `apps/web/client`.
- Colours and shapes: `shared/brand/theme.json`. Then run `bun run theme:generate` there: it writes the web's `theme.css` and the app's `app_colors.dart`.

## Safety
- Never commit `.env`, `env.json` or keys. Never put a secret in a `VITE_*` value.
- Never change live data, or the [login addresses](./web/ARCHITECTURE.md#login-addresses), without asking.

## Done means checked
- Run the checks in the app's `CLAUDE.md` and look at the changed screens.
- Update the docs the change affects. Keep them short, and only about how things are now.
