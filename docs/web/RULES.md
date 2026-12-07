# Rules — DayFlow (web)

Shared rules (database, secrets, redirects): [docs/RULES.md](../RULES.md). Product: [PRD.md](../PRD.md) · Structure: [ARCHITECTURE.md](./ARCHITECTURE.md) · Look: [DESIGN.md](./DESIGN.md) · Refactor: [REFACTOR_PLAN.md](./REFACTOR_PLAN.md).

## Simplicity-first engineering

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

## Non-negotiable (web)

- Supabase only through `services/`. Features never import `supabaseClient`.
- Table and column names only in `services/db.ts`.

## UX

- Confirm every delete with `ConfirmationModal` (name what goes).
- Toast after every mutation. Never fail silently.
- Never fail validation silently: keep submit clickable and toast what’s missing (shared dialogs use `useDialogForm`).
- Unsaved-changes guard on dirty forms.
- Every list/detail screen: loading, empty, error. Loading shaped like that screen (`Phantom` / table / chart skeletons).
- One primary action per page. Row actions in `RowActionsMenu`.
- Disable controls while saving.

## Naming

| Thing | Convention |
|-------|------------|
| Component | `PascalCase.tsx`, named export, one per file |
| Hook | `useCamelCase.ts` |
| Service | `<domain>Service.ts` |
| Route constants | `UPPER_SNAKE` in `app/constants/` |
| Folders | `kebab-case` |
| DB columns in code | `snake_case` as stored |

## Folders

- Feature folders: `features/<portal>/<feature>/{components,hooks,pages,constants,types,utils}` — only create what you need.
- Pages compose; hooks hold logic; services hold queries.
- Shared / cross-portal code in `shared/`. Features do not import other features, except `client-activities`.
- shadcn in `shared/ui/` — wrap in `shared/components/` instead of editing casually.
- Import with `@/`. Lazy-load pages via `lazyRoutePage`.

## Code

- Smallest change. No speculative abstractions.
- Keep presentational files ~120 lines; logic in hooks.
- TypeScript strict. No `any`.
- Semantic tokens only ([DESIGN.md](./DESIGN.md)).
- Entrance motion only through `Reveal` (sign-in demo card is the one exception).
- lucide-react icons · date-fns · brand copy from `brandManifest.json`.

## Client portal

1. Load projects with `fetch_client_portal_projects()`.
2. Activities respect `raised_by` / `forClientPortal`; clients write only `raised_by = 'client'`.
3. Reuse workspace UI through props — never owner-only hooks that assume `user.id` owns the rows.

## Working

- Follow [TASKS.md](./TASKS.md). Verify phone + desktop, light + dark, and update TASKS and [MEMORY.md](./MEMORY.md) when work lands.
- Demo seed scripts (`scripts/seed-present-month-tasks.ts` and friends) may only target the shared demo account — never seed a personal login.

## Engineering principle

Make the existing application simpler, not different for the sake of being different.

Choose the simplest well-structured implementation that satisfies the existing requirements.

Every file, function, component, abstraction and dependency must have a clear purpose.

Code should be easy for a beginner to read, understand, debug and maintain while remaining reliable, secure and production-ready.

Clarity beats cleverness. Simplicity beats unnecessary complexity. Correctness and reliability are never compromised.
