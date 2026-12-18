# Tasks — DayFlow (mobile)

Only what is left to do. What is built: [DESIGN.md](./DESIGN.md) and [ARCHITECTURE.md](./ARCHITECTURE.md). Finished work is in git history.

## 1. Try it on a phone (owner)

The whole app uses the Express API since 2026-12-19. Checked so far: 91 tests, every service and the live chat against the real server code with test data, and an Android build. Not checked on a phone yet.

- [ ] Put `API_URL` (and `WEB_URL` for video calls) in `env.json`. The old Supabase values there are no longer used
- [ ] Email, demo and Google sign-in, sign-up, email change
- [ ] Add, edit and delete on every page, drag todos and notes into order
- [ ] Chat between phone and web, and Join on a meeting (opens the browser)
- [ ] The client portal with a real client login
- [ ] Reminder alerts still fire on time
- [ ] iOS: nothing is tested there (no Xcode on the Mac)

## 2. Before a release (owner)

- [ ] Host the server ([web TASKS](../web/TASKS.md)) and build with its `https` address
- [ ] Decide the app id ([MEMORY.md](./MEMORY.md#decisions-for-the-owner))
- [ ] Replace `images/illustrations/hero-plant-cup.png` (cut from the reference, so soft) with final art
- [ ] Update the Android Gradle plugin to 9.3.1 and Kotlin to 2.4.20: Flutter will soon need them

## Later

- [ ] Push a changed reminder to a closed phone ([REMINDERS.md](./REMINDERS.md)). Needs a Firebase project
- [ ] The Flowy assistant, note images, profile pictures, and setting portal access. Today these are only on web
- [ ] Generate `app_colors.dart` from `shared/brand/theme.json`
