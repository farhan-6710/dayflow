# Security — DayFlow

How access is controlled today. Rules: [RULES.md](./RULES.md) · Data contract: [DATABASE.md](./DATABASE.md) · Auth redirects: [web ARCHITECTURE](./web/ARCHITECTURE.md#auth-redirect-paths).

## Authentication

- Supabase Auth: email and password, plus Google (the only provider). Every app reaches it only through the server's `/auth` routes (`apps/web/server/controllers/authController.js`, `accountController.js`). The web app keeps the login tokens in `localStorage`, the mobile app in its own private storage (`shared_preferences`, not encrypted by the app). Both renew them before they run out and never see a Supabase key.
- Email links and Google use PKCE: the code in a link works only with the secret kept in the browser or app that asked for it.
- Web Google sign-in opens a popup that returns to `/auth/oauth-callback`.
- Desktop (Tauri) opens the system browser, lands on `/auth/desktop-oauth-bridge`, and returns through the `dayflow://auth/callback` deep link; the app trades the code for a session (`utils/auth/oauthDesktop.js`).
- Mobile does the same as desktop, with `app_links` for the deep link (`services/auth_service.dart`).
- Sign-out uses `scope: "local"`, so signing out one device never ends the shared demo account elsewhere.
- Redirect paths must stay exactly as listed in the web ARCHITECTURE and on the Supabase allow list.

## Authorization

- **The Express server decides, for every app.** It checks the Supabase login token (signature, issuer, audience, expiry) on every request, and limits every query to that user. Its database login skips RLS, so a query without the user's id would be a leak: see the Server rules in [web RULES](./web/RULES.md#server).
- **RLS is the second wall.** No app of this version uses it, but anyone can call Supabase with its public key, and the current live site still does. Owners reach rows by `user_id` / `owner_user_id`. UI checks are convenience only.
- Clients never own projects. They reach shared projects only with a confirmed email, the "Portal access" switch on, and an active client and project. They write activities only with `raised_by = 'client'`.
- Chat and meetings follow the same rule: only the freelancer and the client of the project. The live connection needs a valid login token, a message goes out only to the people who have access at that moment, and a meeting link opens for nobody else. People edit and delete only their own side's messages, and set only their own side's reaction.
- The portal functions run as security definer and only signed-in users may call them (not `anon`); `handle_new_user()` cannot be called through the API. Every RLS policy uses `(select auth.uid())`.
- Apps never change schema, RLS or data rules; owner-requested migrations go through the Supabase connector ([DATABASE.md](./DATABASE.md#applying-migrations)). Never grant `SELECT` on `auth.users`.

## Secrets and environment

| Value | Where | Exposure |
|-------|-------|----------|
| `DATABASE_URL` | `apps/web/server/.env`, later the server's host | **Secret. Full access to all data** |
| `GEMINI_API_KEY` | `apps/web/server/.env`, later the server's host | **Secret** |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | `apps/web/server/.env`, later the server's host | Public by design, but only the server uses them |
| `VITE_API_URL`, `VITE_APP_ORIGIN` | `apps/web/client/.env`, Vercel | Public |
| `API_URL`, `WEB_URL` | `apps/mobile/env.json`, built into the app | Public |

- Names and explanations only: [server](../apps/web/server/.env.example), [client](../apps/web/client/.env.example). Never commit `.env`.
- Only `VITE_*` variables reach the browser. Never put a secret in one.
- GitHub holds no secrets: there are no workflows.

## Demo account

A shared public account whose credentials are shown on the sign-in screen (`apps/web/client/src/constants/auth/demoAccount.js`). It is intentionally public: treat its data as visible to anyone. Seed scripts may only target it.

## Limits

- Login routes: 100 requests per address in 15 minutes. Assistant: 30 per user in a minute. Chat: 60 messages per user in a minute (`rateLimits.js`). The server trusts one proxy in front of it for the visitor's address (`trust proxy`), so it must run behind its host's proxy.
- Calls to Supabase stop after 20 seconds, to Gemini after 30. Bodies are at most 5 MB.

## Video meetings

Video and sound go directly between the two browsers, encrypted by WebRTC, and are never stored. To reach each other the browsers share their network addresses, and ask Google's public STUN server for their own. Camera and microphone stop when the page closes.

## Assistant

`POST /assistant` needs a signed-in user and takes at most 40 turns of 4,000 characters each. The Gemini key and the instructions stay on the server. The browser runs the tools through the normal API, so the assistant sees only what the user can see. Internal errors are logged, and the user gets a general message.

## Storage

- `note-images` (migration 006) is a public bucket: anyone with an image's exact link can view it. Paths are `<user id>/<random uuid>.<ext>`, so links cannot be guessed. Only signed-in users may upload or delete, and only inside their own folder; type and 5 MB size are limited by the bucket and checked in the browser first.
- Images are not removed when their note is deleted (no server job); they stay reachable by link.

## Client-side protections

- Stored links are free text; `safeExternalHref` allows only `http`, `https` and `mailto`, so `javascript:` links never render. The note editor uses the same check for links inside a note.
- No `dangerouslySetInnerHTML` in the app.
- Mobile opens only `http`, `https` and `mailto` links too (`utils/safe_link.dart`). Plain `http` to the API is for development; release builds need `https`.
- Desktop: Tauri CSP limits connections to the API; capabilities are limited to core window, opener and deep-link permissions.

## Known gaps

- Supabase sees every login come from the server's one address, so its own limits count all users together.
- The server encrypts its database connection but does not verify the certificate (`sslmode=no-verify`).
- Supabase "Confirm email" must stay on: portal access trusts confirmed emails.
- Leaked-password protection in Supabase is off until the owner turns it on.
