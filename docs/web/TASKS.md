# Tasks — DayFlow (web)

Only what is left to do. What is built: [PRD](../PRD.md) and [ARCHITECTURE](./ARCHITECTURE.md). Finished work is in git history. Mobile: [mobile TASKS](../mobile/TASKS.md).

## 1. Try the Express version on the real project (owner)

Everything below passed on test data: 293 API and live checks, 83 browser checks of chat and meetings, the main forms and every page in the browser. On the real project these work: opening every workspace page, password and Google sign-in, Google sign-up, the sign-up form with its confirmation email, setting a password, and asking the assistant a question.

- [ ] Password reset and email change
- [ ] Apply migration `009_activity_messages` to the live database. The chat needs it
- [ ] A video meeting between two real devices on different networks, with real cameras. Passed so far with test cameras on one computer. If it stays on "Connecting", add a TURN server (`TURN_URL` in `apps/web/server/.env`)
- [ ] A video meeting in the desktop app
- [ ] Add, edit and delete items, a note image, drag to reorder

## 2. Go live (owner)

- [ ] Choose a host for `apps/web/server` that allows WebSockets, and run one instance. Set its `.env` values there, and `CLIENT_ORIGIN` to the live address plus `tauri://localhost`
- [ ] Vercel: set `VITE_API_URL` to the server's address
- [ ] Put the server's address in the desktop CSP, as `https://` and `wss://` (`src-tauri/tauri.conf.json`)
- [ ] Only then merge `feat/express-backend` into `main`
- [ ] After the live site works: delete the `assistant` Edge Function and its secret in Supabase, and the old `VITE_SUPABASE_…` values in Vercel
- [ ] New desktop release. The installed ones use the old tables
- [ ] Paste the site address into WhatsApp to check the share card

## 3. Test portal access with real logins (owner)

- [ ] Four logins: only a freelancer, client of one, client of two, and both roles
- [ ] Sign up without opening the confirmation email: no portal access
- [ ] Change the email of a client with access: access turns off

## 4. Decide (owner)

- [ ] [NAMING_PLAN.md](../NAMING_PLAN.md): nothing is renamed before that
- [ ] Four settings do nothing yet: in-app reminders, email updates, desktop notifications, weekly digest. Build them or remove them
- [ ] The coral headline colour is hard to read for some people on the light theme (contrast 2.4, the guideline is 3). Darken it or keep the brand colour
- [ ] Drop the `old_…` tables once everything runs on the new ones
- [ ] Supabase → Auth → Passwords: turn on leaked-password protection

## Ideas, not planned

- Chat: unread counts, and notifications when the chat is not open
- Meetings: screen sharing, more than two people
- Reminders and emails sent by the server. Today alerts need an open tab
- A "shared with client" switch per project, files on projects, private note images
- Desktop notifications, and building desktop releases automatically
- Automated tests in the repo
