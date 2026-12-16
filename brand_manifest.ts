// Brand manifest: the single source of truth for brand values.
// Plain data only: no logic and no secrets. Unknown values are "TBD".
// Colours and fonts live in shared/brand/theme.json. The Flutter app reads a generated copy of this file:
// run `bun run brand:generate` in apps/web after editing it.

export const BRAND = {
  name: "DayFlow",
  tagline: "Organize your day. Elevate your flow.",
  description: "A workspace built for freelancers to manage clients, projects, tasks, meetings, notes, reminders, and more — all in one place.",
  shortDescription: "A freelancer workspace for clients, projects, tasks, and day-to-day work.",
  positioning: "freelancer-workspace",
  assistant: {
    name: "Flowy",
  },
  siteUrl: "https://dayflow-web-version.vercel.app",
  logo: {
    favicon: {
      light: "/favicon-light.png",
      dark: "/favicon-dark.png",
    },
    appleTouch: "/apple-touch-icon.png",
  },
  seo: {
    title: "DayFlow | Freelancer Workspace",
    description: "A workspace built for freelancers to manage clients, projects, tasks, meetings, notes, reminders, and more — all in one place.",
    locale: "en_US",
    themeColor: "#e9e4d8",
    image: {
      url: "/share-card.jpg",
      width: 1200,
      height: 630,
      type: "image/jpeg",
      alt: "DayFlow: Organize your day. Elevate your flow. The workspace dashboard with tasks, projects and clients.",
    },
  },
  portals: {
    workspace: {
      id: "workspace-portal",
      key: "workspace-portal",
      name: "Workspace",
      label: "Workspace Portal",
      subtitle: "Workspace",
      description: "Your owner workspace to run client work, personal tasks, and daily operations.",
      routeBase: "/workspace",
      features: [
        {
          name: "Clients",
          description: "Keep client records and conversations organized.",
        },
        {
          name: "Projects",
          description: "Track client and personal projects end to end.",
        },
        {
          name: "Tasks & calendar",
          description: "Plan, prioritize, and schedule the day.",
        },
        {
          name: "Meetings & calls",
          description: "Log client activities alongside project work.",
        },
        {
          name: "Notes",
          description: "Capture project context and reference details.",
        },
        {
          name: "Reminders",
          description: "Stay on top of recurring daily follow-ups.",
        },
      ],
    },
    client: {
      id: "client-portal",
      key: "client-portal",
      name: "Client Portal",
      label: "Client Portal",
      subtitle: "Client Portal",
      description: "A focused portal for clients to follow shared work and raise activities.",
      routeBase: "/client-portal",
      features: [
        {
          name: "Shared projects",
          description: "View projects shared by the workspace owner.",
        },
        {
          name: "Raise activities",
          description: "Submit tasks, meetings, and calls for review.",
        },
        {
          name: "Progress updates",
          description: "Stay aligned with notifications and status changes.",
        },
        {
          name: "Project analytics",
          description: "See a clear snapshot of shared project activity.",
        },
      ],
    },
  },
  audience: "Freelancers managing clients, projects and their day, plus their clients through the client portal",
  voice: {
    use: "TBD",
    avoid: "TBD",
  },
  contact: {
    email: "TBD",
  },
  socials: "TBD",
} as const;

export type Brand = typeof BRAND;
