# Tasks

Only what is left.

## Go live
How to do the first three: [Deploy](./DEPLOY.md).

- [ ] Render: create the server
- [ ] Vercel: set `VITE_API_URL` and `VITE_APP_ORIGIN`. Remove the old `VITE_SUPABASE_…` values
- [ ] UptimeRobot: ping the server
- [ ] Desktop: put the server's address in the CSP in `src-tauri/tauri.conf.json`, as `https://` and `wss://`
- [ ] Build a new desktop release
- [ ] When all of it works: drop `df_activity_calls`
- [ ] Supabase → Auth → Passwords: turn on leaked-password protection

## Try on the real project
- [ ] Password reset and email change
- [ ] Chat between a freelancer and a client
- [ ] A video meeting between two devices on different networks, also in the desktop app, with screen sharing and sound. If it stays on "Connecting", set a TURN server
- [ ] Portal access with real logins: one client, a client of two freelancers, and after changing a client's email
- [ ] Mobile on a phone: sign-in, every page, chat, the client portal, reminder alerts. iOS is not tested at all

## Before a mobile release
- [ ] Build with the server's `https` address in `API_URL`
- [ ] Choose the app id. It is `com.dayflow.dayflow` now and hard to change after a release
- [ ] Replace `hero-plant-cup.png`, which is soft

## Decide
- [ ] Four settings are saved but do nothing: in-app reminders, email updates, desktop notifications, weekly digest. Build or remove them
- [ ] The coral headline is hard to read for some people on the light theme. Darken it or keep the brand colour
