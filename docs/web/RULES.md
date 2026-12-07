# Rules — DayFlow (web)

Mandatory for every change in `apps/web` and `supabase/functions`. Shared rules (database, secrets, redirects): [docs/RULES.md](../RULES.md). Security: [SECURITY.md](../SECURITY.md). Product: [PRD.md](../PRD.md) · Structure: [ARCHITECTURE.md](./ARCHITECTURE.md) · Look: [DESIGN.md](./DESIGN.md) · Refactor: [REFACTOR_PLAN.md](./REFACTOR_PLAN.md).

## 1. Simplicity-first engineering

Apply KISS, YAGNI and Occam's Razor throughout the entire codebase.

- Remove unnecessary abstraction layers, wrappers and architectural complexity.
- Remove unnecessary custom hooks, utilities and helper functions.
- Replace complex generic implementations with simple, specific solutions where appropriate.
- Simplify nested conditions and complicated business logic.
- Reuse existing working patterns instead of introducing new patterns unnecessarily.
- Repetition is acceptable when it improves readability.
- One function should perform one clear responsibility.
- Prefer native language features and straightforward logic.
- Avoid premature optimization.
- Handle real-world edge cases without overengineering.
- Maintain strict TypeScript and production-level reliability.

The target is beginner-friendly, straightforward, production-ready code. Simple does not mean incomplete, insecure or poorly engineered.

| Principle | Meaning |
|-----------|---------|
| KISS | Prefer straightforward solutions. |
| YAGNI | Do not build abstractions or features that are not needed. |
| Occam's Razor | Prefer the simplest solution that solves the problem correctly. |
| Readable code | Any beginner or developer should understand the implementation. |
| Pragmatic engineering | Handle real-world edge cases without overengineering. |

- Handle loading, error, empty, invalid and unexpected states intentionally.
- Follow existing project conventions and documented decisions.
- Prioritize readability, reliability and maintainability over fewer lines.

## 2. File size (hard rule)

**No source file exceeds 120 lines**, including imports, blank lines and comments.

- Split before a file passes the limit: extract meaningful child components, hooks, services, utilities, constants or types.
- Each file has one clear responsibility. Do not create meaningless files just to meet the limit, and do not split cohesive logic.
- Exempt: shadcn primitives in `src/shared/ui/`, generated files (`shared/brand/theme.css`, `shared/brand/theme.ts`, `apps/mobile/lib/core/constants/brand_manifest.dart`, `src-tauri/gen/`), and type declarations (`*.d.ts`). Any other exemption is listed here with its reason.

## 3. Naming

| Item | Convention |
|------|------------|
| Constants | `SCREAMING_SNAKE_CASE` (route paths in `src/app/constants/`) |
| Components and component files | `PascalCase.tsx`, named export, one component per file |
| Variables and functions | `camelCase` |
| Custom hooks | `use` + camelCase, in `useThing.ts` |
| Types and interfaces | `PascalCase` |
| Services | `<domain>Service.ts`; utilities: descriptive `camelCase.ts` |
| Folders and route segments | `kebab-case` |
| Database columns in code | `snake_case`, as stored |

## 4. Architecture and folders

Vite + React SPA. `page` → `hook` → `service` → Supabase.

| Folder (`apps/web/src`) | Holds |
|--------|-------|
| `app/` | Router, lazy routes, route constants |
| `features/<portal>/<feature>/` | `components/`, `hooks/`, `pages/`, `constants/`, `types/`, `utils/`, only those it needs |
| `services/` | Every Supabase call; table and column names only in `services/db.ts` |
| `shared/` | Code used by more than one feature or portal (`components/`, `hooks/`, `utils/`, `constants/`, `types/`, `providers/`, `layouts/`) |
| `shared/ui/` | shadcn primitives; wrap them in `shared/components/` rather than editing |

- Keep feature-specific code close to its feature. Features do not import other features, except `client-activities` and the app layouts.
- Pages compose; hooks hold state and logic; services hold queries. No Supabase calls in components or hooks.
- Add folders only when they improve organization. Do not restructure working code for aesthetics.
- Import with `@/`. Lazy-load pages via `lazyRoutePage`.

## 5. One source of truth

- Brand copy: `brandManifest.json` (repo root), read through `src/shared/brand/brandManifest.ts`. Never hard-code the name, tagline, descriptions, portal names or assistant name.
- Design tokens: `shared/brand/theme.json` (colours, fonts, radius, shadows). Semantic classes only, no hex in components.
- Routes in `src/app/constants/`; image paths in `src/shared/constants/`.
- Environment-specific values in env vars ([`apps/web/.env.example`](../../apps/web/.env.example)). Only `VITE_*` values reach the browser; never put a server secret in one.
- Shared files only when they genuinely improve consistency; follow the same pattern for similar features.

## 6. UI/UX and components

- Follow [DESIGN.md](./DESIGN.md). Preserve the visual identity unless a change is in the approved scope.
- Every page works on phone, tablet and desktop, in light and dark, and respects `prefers-reduced-motion`.
- Entrance motion only through `Reveal` (the sign-in demo card and the site's `BlurIn` are the exceptions).
- Every list or detail screen has loading (shaped like the screen: `Phantom`, table or chart skeletons), empty and error states.
- Confirm every delete with `ConfirmationModal`, naming what goes. Toast after every mutation; never fail silently.
- Never fail validation silently: keep submit clickable and toast what is missing (shared dialogs use `useDialogForm`). Disable controls while saving.
- Unsaved-changes guard on dirty forms. One primary action per page; row actions in `RowActionsMenu`.
- Small components, no deep JSX nesting, no needless wrappers, no prop drilling, no tangled conditional rendering.
- Every control does what its label says. Semantic HTML, labelled icon buttons, keyboard access, visible focus.
- Icons from `lucide-react`; dates with `date-fns`.

## 7. Functions, state and errors

- One responsibility per function. Early returns instead of deep nesting; name complex conditions.
- Follow the rules of hooks. Avoid unnecessary state, effects and re-renders; never keep two copies of state in sync.
- Simplest state that works: local state, then a provider only when several screens truly share it.
- API calls in services; reusable stateful logic in hooks.
- Validate input at system boundaries. Show clear error messages. Never silently swallow an error; log it and tell the user.
- Save functions toast, log and rethrow (the unsaved-changes modal needs the rejection); form submit handlers then end with `.catch(() => undefined)`, since the user has already seen the error. Comment every other empty `catch`.
- No redundant validation or defensive checks.

## 8. TypeScript and quality

- Strict TypeScript. Type parameters, return values, props and API responses. Never `any`; avoid needless `as` casts; use `as const` where it helps.
- A component's props type lives in the component file. Types used by several files go in the feature's `types/` or, across features, `src/shared/types/`.
- Remove unused code, files and dependencies. Add a dependency only for a clear requirement.

## 9. Security and scope

- Follow [SECURITY.md](../SECURITY.md). No secrets in code or the client bundle; never commit real credentials.
- RLS is the access contract; UI restrictions are never the only check. Do not change database permissions, RLS or authorization.
- Use Supabase Auth sessions; no insecure shortcuts. Preserve existing security controls.
- Build nothing outside the [PRD](../PRD.md). Understand the impact before any destructive change.
- Never claim a feature works unless it is implemented and verified.

## 10. Client portal

1. Load projects with `fetch_client_portal_projects()`.
2. Activities respect `raised_by` / `forClientPortal`; clients write only `raised_by = 'client'`.
3. Reuse workspace UI through props, never owner-only hooks that assume `user.id` owns the rows.

## 11. Workflow

- Understand the code and docs before changing anything. Work in small, verifiable steps; keep the app running.
- Reuse working code. No unrelated refactors or scope creep.
- Before finishing: `bun run lint`, `bunx tsc -b --noEmit` and `bun run build` pass; check phone and desktop, light and dark.
- Update [TASKS.md](./TASKS.md), [MEMORY.md](./MEMORY.md) and any doc the change affects. Never mark work done without verification.
- Demo seed scripts (`scripts/seed-*.ts`) may only target the shared demo account, never a personal login.

## Engineering principle

Make the existing application simpler, not different for the sake of being different.

Choose the simplest well-structured implementation that satisfies the existing requirements.

Every file, function, component, abstraction and dependency must have a clear purpose.

Code should be easy for a beginner to read, understand, debug and maintain while remaining reliable, secure and production-ready.

Clarity beats cleverness. Simplicity beats unnecessary complexity. Correctness and reliability are never compromised.
