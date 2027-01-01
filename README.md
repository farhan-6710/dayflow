![DayFlow Banner](./apps/web/client/design/brand/brand-promotion-banner-img-dark.png)

# DayFlow

A workspace for freelancers: clients, projects, tasks, meetings, notes and reminders in one place, with a portal for their clients.

| Folder | What | Built with |
| --- | --- | --- |
| `apps/web/client` | Web app and public website | React 19, Vite, Tailwind 4, shadcn/ui, TanStack Query |
| `apps/web/client/src-tauri` | Desktop app (macOS, Windows) | Tauri 2 |
| `apps/web/server` | API for every app | Express 5, Bun, Socket.IO |
| `apps/mobile` | Android and iOS app | Flutter |
| `scripts/migrations` | The database | Supabase Postgres |

## Run it

Needs [Bun](https://bun.sh). Start the server:

```sh
cd apps/web/server
cp .env.example .env     # then fill in the values
bun install
bun run dev              # http://localhost:4000
```

Start the web app in a second terminal:

```sh
cd apps/web/client
bun install
bun run dev              # http://localhost:5173
```

The values are explained in [`server/.env.example`](./apps/web/server/.env.example) and [`client/.env.example`](./apps/web/client/.env.example). Mobile: [apps/mobile/CLAUDE.md](./apps/mobile/CLAUDE.md).

## More commands

- Checks and the desktop app: [apps/web/CLAUDE.md](./apps/web/CLAUDE.md)
- After a change of the brand or colours: [One source](./docs/RULES.md#one-source). Of the logo: [Logos and icons](./docs/web/DESIGN.md#logos-and-icons)
- `bun run seed:present-month-tasks`, from `apps/web/server`: replaces this month's tasks of the demo account, in the live database

## Docs

[Rules](./docs/RULES.md) · [What we build](./docs/PRD.md) · [What is left](./docs/TASKS.md) · [Database](./docs/DATABASE.md) · [Deploy](./docs/DEPLOY.md) · [Security](./docs/SECURITY.md) · Web: [how it works](./docs/web/ARCHITECTURE.md), [design](./docs/web/DESIGN.md) · Mobile: [how it works](./docs/mobile/ARCHITECTURE.md), [design](./docs/mobile/DESIGN.md)

## Try it

Open [dayflow-web-version.vercel.app](https://dayflow-web-version.vercel.app/) and sign in with the demo account on the login screen, or create your own. Clients use the [client portal login](https://dayflow-web-version.vercel.app/client-portal/auth), with the email their freelancer gave portal access to. The same account works on desktop and mobile.

## Install the desktop app

Download the file for your computer from the [releases](https://github.com/farhan-6710/dayflow/releases): `.dmg` for a Mac with Apple silicon, `.exe` for Windows (not in every release). The app is not signed, so the system may block it:

- **macOS** says "DayFlow is damaged and can't be opened": move it to Applications, run the command below, and open it again.
- **Windows:** More info → Run anyway.

```bash
xattr -cr /Applications/DayFlow.app
```
