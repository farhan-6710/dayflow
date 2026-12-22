# Security

## Login
- Supabase Auth: email and password, or Google. Apps reach it only through the server's `/auth` routes.
- The login tokens are in `localStorage` on web and in private app storage on mobile. They are renewed before they run out.
- A link from an email or Google works only in the browser or app that asked for it (PKCE).
- Signing out ends the session on that device only.
- "Confirm email" in Supabase must stay on: portal access trusts confirmed emails.

## Access
- **The server decides.** It checks the login token on every request and limits every query to that user. Its database login skips row level security, so a query without the user's id would leak data.
- Row level security stays on for anyone who calls Supabase directly.
- A client sees a project only with a confirmed email, "Portal access" on, and an active client and project. They change only what they raised.
- Freelancers cannot add their own email as a client, or give themselves portal access.
- A client whose email changes loses access until it is given again.
- Chat and meetings are only for the freelancer and the client of the project.

## Secrets

| Value | Where |
|-------|-------|
| `DATABASE_URL`, `GEMINI_API_KEY`, `MEET_SCRIPT_SECRET` | `apps/web/server/.env` and Render. **Secret** |
| `MEET_SCRIPT_URL` | `apps/web/server/.env` and Render. Only the server knows it |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | `apps/web/server/.env` and Render |
| `VITE_API_URL`, `VITE_APP_ORIGIN` | `apps/web/client/.env` and Vercel, public |
| `API_URL`, `WEB_URL` | `apps/mobile/env.json`, public |

## Limits
- Login: 100 requests per address in 15 minutes. Assistant: 30 per user in a minute. Chat: 60 per user in a minute.
- Bodies up to 5 MB. Calls to Supabase stop after 20 seconds, to Gemini after 30.

## Good to know
- The demo account is public on purpose. The seed script only touches that account.
- Note images have secret addresses, but anyone with the link can open them. Deleting a note keeps its images.
- Saved links open only when they start with `http`, `https` or `mailto`.
- The Google Meet script answers only with the shared secret. Meet links are saved with the meeting, and anyone with a link can ask to join it.
- The server's database connection is encrypted, but its certificate is not checked (`sslmode=no-verify`).
