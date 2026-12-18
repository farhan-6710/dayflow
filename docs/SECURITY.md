# Security — DayFlow

How access is controlled today. Rules: [RULES.md](./RULES.md) · Data contract: [DATABASE.md](./DATABASE.md) · Auth redirects: [web ARCHITECTURE](./web/ARCHITECTURE.md#auth-redirect-paths).

## Authentication

- Supabase Auth: email and password, plus Google OAuth (the only provider). Client: `apps/web/src/services/supabase/supabaseClient.ts` with PKCE, a persisted session and auto refresh.
- Web Google sign-in opens a popup that returns to `/auth/oauth-callback`.
- Desktop (Tauri) opens the system browser, lands on `/auth/desktop-oauth-bridge`, and returns through the `dayflow://auth/callback` deep link; the app trades the code for a session (`exchangeOAuthCode` in `services/auth/authService.ts`).
- Sign-out uses `scope: "local"`, so signing out one device never ends the shared demo account elsewhere.
- Redirect paths must stay exactly as listed in the web ARCHITECTURE and on the Supabase allow list.

## Authorization

- **RLS is the access contract.** Owners reach rows by `user_id` / `owner_user_id`. UI checks are convenience only.
- Clients never own projects. They reach data only through `link_client_portal_user`, `fetch_client_portal_projects` and `client_portal_can_access_project`, and write activities only with `raised_by = 'client'`.
- The portal functions run as security definer and only signed-in users may call them (not `anon`); `handle_new_user()` cannot be called through the API. Every RLS policy uses `(select auth.uid())`.
- Apps never change schema, RLS or data rules; owner-requested migrations go through the Supabase connector ([DATABASE.md](./DATABASE.md#applying-migrations)). Never grant `SELECT` on `auth.users`.

## Secrets and environment

| Value | Where | Exposure |
|-------|-------|----------|
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` | `apps/web/.env`, Vercel | Public by design (shipped in the bundle) |
| `VITE_APP_ORIGIN` | `apps/web/.env`, Vercel | Public |
| `SEED_EMAIL` / `SEED_PASSWORD` (or `EMAIL` / `PASSWORD`) | `apps/web/.env`, local only | Never in the bundle; demo account only |
| `GEMINI_API_KEY` | `supabase/functions/.env`, Supabase secrets | Server only |

- Names only in [`apps/web/.env.example`](../apps/web/.env.example) and [`supabase/functions/.env.example`](../supabase/functions/.env.example). Never commit `.env`.
- Only `VITE_*` variables reach the browser. Never put a service-role key or other secret in one.

## Demo account

A shared public account whose credentials are shown on the sign-in screen (`apps/web/src/constants/auth/demoAccount.ts`). It is intentionally public: treat its data as visible to anyone. Seed scripts may only target it.

## Assistant Edge Function

`supabase/functions/assistant` rejects requests without a valid user session (401), accepts only `POST`, and caps the request size (40 turns, 4,000 characters per text part). The Gemini key stays in the function. Tools run in the browser through normal services, so RLS applies to everything the assistant reads or writes. CORS allows any origin; the session token is still required.

## Storage

- `note-images` (migration 006) is a public bucket: anyone with an image's exact link can view it. Paths are `<user id>/<random uuid>.<ext>`, so links cannot be guessed. Only signed-in users may upload or delete, and only inside their own folder; type and 5 MB size are limited by the bucket and checked in the browser first.
- Images are not removed when their note is deleted (no server job); they stay reachable by link.

## Client-side protections

- Stored links are free text; `safeExternalHref` allows only `http`, `https` and `mailto`, so `javascript:` links never render. The note editor uses the same check for links inside a note.
- No `dangerouslySetInnerHTML` in the app.
- Desktop: Tauri CSP limits connections to Supabase hosts; capabilities are limited to core window, opener and deep-link permissions.

## Known gaps (TBD by the owner)

- No server-side rate limiting on the assistant beyond Supabase defaults.
- The assistant's CORS is open to any origin.
