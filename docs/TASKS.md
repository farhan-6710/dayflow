# Tasks

Only what is left.

## Go live
The server and the web app are live. How to do the rest: [Deploy](./DEPLOY.md).

- [ ] Vercel: remove the old `VITE_SUPABASE_…` values, if they are still there
- [ ] UptimeRobot: check that the monitor is set up and running
- [ ] Windows: build the `.exe` and add it to the latest release
- [ ] After the next release, on the live database: fill `completed_at` again for tasks saved by the old server. Then drop the tables `df_activity_calls` and `df_notifications`, and the columns `in_app_reminders`, `email_updates`, `desktop_alerts` and `weekly_digest` of `df_profiles`. Nothing uses them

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
