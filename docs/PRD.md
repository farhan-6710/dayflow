# PRD

One place for freelancers to run their clients, projects and daily work, with a portal for their clients.

## Users
- **Freelancer** (`/workspace`): runs client work and their own day.
- **Client** (`/client-portal`): follows shared projects, adds tasks and meetings, chats and joins Google Meet meetings.

## Workspace
- Dashboard with numbers, todo list and time tracker
- My Calendar by month, week and day: the freelancer's tasks, and the client tasks and meetings of their projects, with a client filter
- A task is personal or on a project, which gives its client. Client and project pages list their tasks, and the client portal shows them to read
- Projects with notes and links. Clients with private notes. Every client has at least one project
- Client activities: tasks, meetings (an online one gets a Google Meet link) and a live chat for each project
- Analytics, account, settings and the Flowy assistant, which answers with the user's own Gemini API key from Settings. Reminders are only in the mobile app, where the phone rings them

## Client portal
- Dashboard, projects from every freelancer, activities, analytics, account and settings
- Opens only after the freelancer turns on "Portal access" and the client signs in with that email
- Nobody can be their own client

## Apps
- **Web:** workspace, client portal and the public website
- **Desktop:** the web app in a Tauri window ([releases](https://github.com/farhan-6710/dayflow/releases))
- **Mobile:** Flutter, not in the app stores. The Android file (APK) is with the releases. Home (tasks, to-do list, recent projects, reminders), My Calendar, projects (with notes, links, client activities and chat), reminders, profile and settings. The Flowy assistant. The client portal (shared projects, activities and chat). The rest is only on web, such as giving a client portal access

## Not now
- Server-sent reminders, emails and push messages
- Unread counts for the chat
