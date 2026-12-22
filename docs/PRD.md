# PRD

**Organize your day. Elevate your flow.** One place for freelancers to run their clients, projects and daily work, with a portal for their clients.

## Users
- **Freelancer** (`/workspace`): runs client work and their own day.
- **Client** (`/client-portal`): follows shared projects, adds tasks and meetings, chats and joins video calls.

## Workspace
- Dashboard with numbers, todo list and time tracker. Tasks calendar by month, week and day. A task can be for a client: the calendar filters by client, and the client's page lists their tasks (web)
- Projects with notes and links. Clients with private notes
- Client activities: tasks, video meetings with screen sharing, and a live chat for each project
- Notifications, analytics, account, settings and the Flowy assistant. Reminders are only in the mobile app, where the phone rings them

## Client portal
- Dashboard, projects from every freelancer, activities, analytics, account and settings
- Opens only after the freelancer turns on "Portal access" and the client signs in with that email
- Nobody can be their own client

## Apps
- **Web:** workspace, client portal and the public website
- **Desktop:** the web app in a Tauri window ([releases](https://github.com/farhan-6710/dayflow/releases))
- **Mobile:** Flutter, not released. Home (tasks, to-do list, recent projects, reminders), tasks, projects (with notes, links, client activities and chat), reminders, profile and settings. The Flowy assistant. The client portal (shared projects, activities and chat). The rest is only on web, such as giving a client portal access. Video calls open in the browser

## Not now
- Server-sent reminders, emails and push messages
- Screen sharing, or more than two people in a meeting
- Unread counts for the chat
