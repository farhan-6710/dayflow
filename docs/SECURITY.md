# Security

## Login
- Supabase Auth: email and password, or Google. Apps reach it only through the server's `/auth` routes.
- The login tokens are in `localStorage` on web and in the phone's secure storage on mobile (Keychain or Keystore). They are renewed before they run out. On mobile they are in no backup, and a new install starts signed out.
- A link from an email or Google works only in the browser or app that asked for it (PKCE).
- Email links and Google return only to a page on an address in `CLIENT_ORIGIN`, or to the mobile app.
- Changing the password needs the old one. It is not needed without a password (Google only), or within an hour after opening a password reset link: the login token says so (`amr`). The web form for a new password opens only from such a link.
- Deleting the account needs the password, if there is one. It deletes the login, all rows of the user and their note images. When a client deletes their login, the freelancer keeps the client and the projects.
- Signing out ends the session on that device only.
- "Confirm email" in Supabase must stay on: portal access trusts confirmed emails.

## Access
- **The server decides.** It checks the login token on every request and limits every query to that user. Its database login skips row level security, so a query without the user's id would leak data.
- Row level security stays on for anyone who calls Supabase directly. A task, note or link may only point to the same user's project or note, and a project to the same user's client.
- A client sees a project only with a confirmed email, "Portal access" on, and an active client and project. They change only what they raised.
- Freelancers cannot add their own email as a client, or give themselves portal access.
- A client whose email changes loses access until it is given again.
- Chat and meetings are only for the freelancer and the client of the project.

## The assistant key
- Each user saves their own Gemini API key in Settings. Only they can replace or remove it, and the server has no key of its own.
- It is in `df_assistant_keys`, encrypted with AES-256-GCM (`server/lib/secretText.js`). Reading it needs `ASSISTANT_KEYS_SECRET`, which only the server has. The id of the user is part of the encryption, so a copied key is useless in another account.
- It has its own table without policies, because users may read their own row of `df_profiles` when they call Supabase directly. Nobody can read this table that way.
- The key never goes back to the app, only its last 4 characters. It is never logged.
- When `ASSISTANT_KEYS_SECRET` is lost or changed, everyone has to add their key again. Keep a safe copy.

## Secrets

| Value | Where |
|-------|-------|
| `DATABASE_URL`, `ASSISTANT_KEYS_SECRET`, `MEET_SCRIPT_SECRET` | `apps/web/server/.env` and Render. **Secret** |
| `MEET_SCRIPT_URL` | `apps/web/server/.env` and Render. Only the server knows it |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | `apps/web/server/.env` and Render |
| `VITE_API_URL`, `VITE_APP_ORIGIN` | `apps/web/client/.env` and Vercel, public |
| `API_URL`, `WEB_URL` | `apps/mobile/env.json`, public |

## Limits
- Login: 100 requests per address in 15 minutes, and 1000 to renew a login. The address comes from Cloudflare, in front of Render (`cf-connecting-ip`).
- Wrong passwords in 15 minutes: 10 per email when signing in, 10 per user when changing the password or deleting the account.
- Google Meet links: 10 per user in an hour. Assistant: 30 per user in a minute. Chat: 60 per user in a minute.
- Bodies up to 5 MB. Calls to Supabase stop after 20 seconds, to Gemini after 30.

## Good to know
- With a Gemini key on the free plan, Google may review and train on what Flowy sends.
- Everyone who uses the demo account shares its API key, and can replace or remove it. Nobody can read it.
- The demo account is public on purpose. Its password, email, name and picture can't be changed, and it can't be deleted. The seed script only touches that account.
- Note images have secret addresses, but anyone with the link can open them. Deleting a note keeps its images.
- Saved links open only when they start with `http`, `https` or `mailto`.
- The Google Meet script answers only with the shared secret. Meet links are saved with the meeting, and anyone with a link can ask to join it.
