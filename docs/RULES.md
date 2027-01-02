# Rules

For every change, in every app. When two options work, take the simpler one. If a rule blocks you, ask the owner.

## Simple first
- **KISS:** the easiest solution that handles every case, that a beginner can read from top to bottom.
- **YAGNI:** build only what is needed now. No "maybe later" options, props or helpers.
- **KISS and YAGNI beat DRY.** Repeating a few clear lines is better than a shared abstraction.
- No extra layers: no repositories, base classes, factories, wrappers or generic CRUD hooks.
- No provider or state package for what TanStack Query, `Query` or a hook already gives.
- Follow the pattern that is already there. Same problem, same solution, everywhere.
- One function does one job. Return early instead of nesting.
- Never change an object in place, make a new one.
- Every value is written once: page addresses, API addresses, query keys, limits. Brand and colours: see [One source](#one-source).
- Import from the file that holds the value: no re-exports, no barrel files.
- A small part, constant or helper that only one file uses stays in that file. It gets its own file when a second one needs it, when a test covers it, or when the file grows too long.
- Files stay under 120 lines (not `components/ui/`, generated files and tests). Split by job, never squeeze code to fit.
- Delete unused code, files, images and packages at once. Git keeps the history.

## Names
Name a thing after **what a person sees on the screen**, so a UI developer finds it without knowing the code. Not after how it works inside.

One thing has one name everywhere, on web and mobile. "Clients" on the screen is `ClientsTable`, `clientsService.js`, `clientsController.js`, `/clients` and the table `df_clients`.

| Use | Not | Why |
|---|---|---|
| `HeaderSearch` | `SearchRegistry` | the search in the header |
| `ActivitySnapshotCard`, `/activity-snapshot` | `OpenCountWidget`, `/open-count` | the card says "Activity snapshot" |
| `DeleteClientDialog` | `ClientActionModal` | says what it asks |
| `ClientDetailHeader` | `ClientHeroShell` | the top of a client's page |
| `useWarnBeforeLeaving` | `useNavigationGuard` | what the user notices |
| `hasUnsavedChanges` | `isDirty` | reads like a sentence |
| `safe_link.dart` | `link_utils.dart` | "utils" says nothing about what is in it |

- The area comes first: `ClientSummary`, `TaskStatusBadge`, `DashboardTodoList`.
- Components and widgets are things (`ClientsTable`), functions are actions (`updateClient`), booleans are claims (`isSaving`).
- The same verbs everywhere: `get` (`fetch` in the web's services), `create`, `update`, `delete`.
- No `Utils`, `Helper`, `Manager`, `Wrapper`, `Outlet`, `shell`, `registry`, `gate`, `guard`, `payload`, `dirty`, `faux` or `resolve`.
- Files: `PascalCase.jsx` components, `useThing.js` hooks, `thingsService.js` services, `kebab-case` folders, `thingsController.js` in the server, `snake_case.dart` on mobile.
- When a label on the screen changes, its names change with it. But tables, columns, API and page addresses, keys, URL parameters and browser storage keys that are already live need the owner's yes: saved data, links and installed apps depend on them.

## Comments
- One short line above each step that needs it, in plain words: `// Fetch the tasks using the tasks API`.
- One line above a component or widget: what it shows on the screen. Explain a prop only when its name does not.
- Say what happens or why. Never repeat the code.

## Data: one pattern
Web: page → `useQuery` / `useMutation` → function in `services/` → our API.
Mobile: screen → `Query` → function in `lib/services/` → our API. The apps talk only to our server.

- Every service function is one request. On web that is one `axios` call with an entry from `constants/API.js`, then `return res.data`. On mobile it goes to `api`.
- Server data lives only in TanStack Query or a `Query`. Use `useState` or `setState` for the rest. No copies of the same data.
- **Ask only for what the screen shows.** Filter, count and limit in the database, never by loading a whole list first.
- Web: the component that changes data owns its `useMutation`: `XFormDialog` saves, `DeleteXDialog` deletes.
- Mobile: several screens show it: a `Query` in `AppData`. One page shows it: a `Query` in that page. Show it with `LoadView`.
- Mobile: after a save, call `load()` on the query. For tasks, call `AppData.loadTasks()`. Forms save themselves in a `SheetForm`, everything else with `saveWithToast`.

## React
- A page reads in order: state, queries, small functions, loading and error, then one `return`.
- Keep the JSX shallow: what is deeper than about 5 levels becomes its own component.
- Write a custom hook only for a browser API, an animation, or logic that several screens use.

## Flutter
- A screen reads in order: state, queries, small functions, then one `build`.
- Keep `build` shallow: deeper parts go in a small `_part()` method. A title with a line under it is `TitleAndNote`.
- Flutter built-ins before packages. Open a screen with `Navigator.push`.
- Data classes never change. They read and write their own JSON. Check `context.mounted` after `await`.
- `package:dayflow/` imports, and Material from `package:material_ui/`.

## Loading, error and empty: the same everywhere
On mobile, `LoadView` shows loading and errors, and `showAppConfirmDialog` asks.

- **Loading:** `isPending` shows a skeleton in the shape of the page. A reload keeps the content.
- **Error:** `isError` shows `ErrorBanner` with "Try again". After `isLoadingError`, hide the content: never show "0" or "nothing here" for data that did not load.
- **Empty:** loaded, but no rows: `EmptyState` says what to do next. A search without a match says that instead.
- **Saving:** the button or menu is off and shows a spinner, so a double click saves once.
- **Saved:** a toast, then load again (`invalidateQueries`), then close the form.
- **Failed:** a toast with the message of the server: `onError: (error) => showToast("error", error.message)`. The form stays open with what was typed.
- **Delete:** ask first, with `ConfirmationModal`. Also ask before leaving a form with unsaved changes.
- **Gone:** a row can be deleted on another device. Its page says so and never crashes.
- **Long text and large letters:** text wraps or ends in "…". It never pushes a button off the screen.
- **Not filled in:** an optional value can be empty everywhere it shows.

## Server
- Plain JavaScript. `routes/x.js` lists the addresses. `controllers/xController.js` holds the functions, with plain SQL.
- **The server decides every rule** and answers `{ error: "clear message" }`. A form only checks that required fields are filled.
- Every query is limited to the signed-in user (`res.locals.userId`). A row of someone else, or a deleted one, is a 404. A change that touched no row is never a success.
- Check every value that comes in: required, allowed, not too long. One or two checks stand in the function, more go in a small function that returns the first mistake or `null`.
- Changes that belong together are one statement or one transaction: all saved, or nothing.
- Answer only what the screen uses. Log the raw error, never send it.
- Values go in as `$1`, never inside the SQL text.
- Addresses are nouns, at most one level below a row: `GET /clients`, `PUT /clients/:id/portal-access`. Keys have the name of their label or column: `open_client_tasks`, not `tasks`.
- New address: controller, route, `constants/API.js`, service, and the fake server in `apps/mobile/test/` when mobile uses it. Installed apps keep calling the old ones, so keep those working.

## Database
- Change it only when the owner asks ([how](./DATABASE.md#change-the-database)).
- Plain tables, few columns. A table, column, trigger, function or index needs something that uses it today. Never save what can be worked out.

## Look
- Phone first: every page works from 310 wide, in light and dark, with large text, the keyboard, a screen reader and reduced motion.
- Colours only from the theme (`context.palette` on mobile). Parts and patterns: [web](./web/DESIGN.md), [mobile](./mobile/DESIGN.md).

## One source
From `apps/web/client`, after a change of:
- Brand name and texts, `brand_manifest.js`: run `bun run brand:generate`.
- Colours and shapes, `shared/brand/theme.json`: run `bun run theme:generate`. It writes the web's `theme.css` and the app's `app_colors.dart`.

## Tests
- Logic with edge cases (dates, counts, links, order) gets a small test in `apps/web/client/test/` (Vitest) or `apps/mobile/test/`. The test name says the rule in plain words.
- On web use `bun run test`: plain `bun test` starts another runner.

## Safety
- Ask before a change of the tables, access rules, login, [login addresses](./web/ARCHITECTURE.md#login-addresses) or a service we depend on. Never change live data without asking.
- A refactor of the code keeps the behaviour, texts and design, unless the owner asks to change them too. A design refactor changes the look and keeps the behaviour.
- The repository is public. Never commit `.env`, `env.json`, keys, or details of an open weakness. No secret in a `VITE_*` value, and never add Supabase's service role key.
- Commit and push only when asked. A push to `main` changes the live website and server.

## Done means checked
- Run the checks in the app's `CLAUDE.md` and look at the changed screens.
- Update the docs the change affects. Keep them short, and only about how things are now. Each fact stands in one doc: link to it.
