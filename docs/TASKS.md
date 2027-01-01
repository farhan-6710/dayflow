# Tasks

Only what is left.

## Go live
The server and the web app are live. How to do the rest: [Deploy](./DEPLOY.md).

- [ ] Vercel: remove the old `VITE_SUPABASE_…` values, if they are still there
- [ ] UptimeRobot: ping the server
- [ ] Windows: build the `.exe` and add it to the latest release
- [ ] Drop `df_activity_calls` from the live database. Nothing uses it
- [ ] Supabase → Auth → Passwords: turn on leaked-password protection

## Try on the real project
- [ ] Password reset and email change
- [ ] Chat between a freelancer and a client
- [ ] Google Meet links: deploy the Apps Script and set `MEET_SCRIPT_URL` and `MEET_SCRIPT_SECRET` on Render ([how](./DEPLOY.md#google-meet-links)), then create an online meeting on web and mobile
- [ ] Portal access with real logins: one client, a client of two freelancers, and after changing a client's email
- [ ] Mobile on a phone: sign-in, every page, chat, an email change, reminder alerts. iOS is not tested at all

## Before the app stores
- [ ] Build with the server's `https` address in `API_URL`
- [ ] Sign the Android build with our own key. It uses the debug key of this computer now
- [ ] Choose the app id. It is `com.dayflow.dayflow` now and hard to change after a release

## Decide
- [ ] Three settings are saved but do nothing: email updates, desktop notifications, weekly digest. Build or remove them. The same for the Notifications page on web: nothing creates a notification
