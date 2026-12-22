# Tasks

Only what is left.

## Go live
The server and the web app are live. How to do the rest: [Deploy](./DEPLOY.md).

- [ ] Vercel: remove the old `VITE_SUPABASE_…` values, if they are still there
- [ ] UptimeRobot: ping the server
- [ ] Build a new desktop release
- [ ] Drop `df_activity_calls` from the live database. Nothing reads it any more
- [ ] Supabase → Auth → Passwords: turn on leaked-password protection

## Try on the real project
- [ ] Password reset and email change
- [ ] Chat between a freelancer and a client
- [ ] A video meeting between two devices on different networks, also in the desktop app, with screen sharing and sound. If it stays on "Connecting", set a TURN server
- [ ] Portal access with real logins: one client, a client of two freelancers, and after changing a client's email
- [ ] Mobile on a phone: sign-in, every page, chat, an email change, reminder alerts. iOS is not tested at all

## Before a mobile release
- [ ] Build with the server's `https` address in `API_URL`
- [ ] Choose the app id. It is `com.dayflow.dayflow` now and hard to change after a release

## Decide
- [ ] Three settings are saved but do nothing: email updates, desktop notifications, weekly digest. Build or remove them. Nothing creates web notifications any more, since reminders are only on mobile
