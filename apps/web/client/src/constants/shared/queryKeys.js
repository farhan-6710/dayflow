// The name of each list loaded from the server. The first word says what it holds, so after a change,
// invalidating the short key (such as QUERY_KEYS.PROJECTS) refreshes every list and page that shows it.
// Keys need no user id: AuthProvider clears everything when another person signs in.
export const QUERY_KEYS = {
  DASHBOARD_STATS: (period = {}) => ["dashboard-stats", period],
  TASK_COMPLETION: ["task-completion"],
  WEEKLY_INSIGHTS: ["weekly-insights"],
  ACTIVITY_SNAPSHOT: ["activity-snapshot"],
  ANALYTICS_STATS: ["analytics-stats"],

  TASKS: ["tasks"],
  TASKS_OF_CALENDAR: ["tasks", "calendar"],
  TASKS_OF_CALENDAR_DAYS: (from, to) => ["tasks", "calendar", from, to],
  TASKS_OF_PROJECT: (projectId) => ["tasks", "project", projectId],
  TASKS_OF_CLIENT: (clientId) => ["tasks", "client", clientId],
  TASKS_OF_PORTAL_PROJECT: (projectId) => ["tasks", "portal", projectId],

  TODOS: ["todos"],

  NOTIFICATIONS: ["notifications"],
  UNREAD_NOTIFICATIONS: ["notifications", "unread"],

  PROJECTS: ["projects"],
  PROJECTS_OF_CLIENT: (clientId) => ["projects", "client", clientId],
  PROJECTS_OF_PORTAL: ["projects", "portal"],
  PROJECT: (projectId) => ["projects", "one", projectId],

  NOTES_OF_PROJECT: (projectId) => ["notes", "project", projectId],
  NOTE: (noteId) => ["notes", "one", noteId],

  LINKS_OF_PROJECT: (projectId) => ["links", "project", projectId],
  LINKS_OF_NOTE: (noteId) => ["links", "note", noteId],

  CLIENTS: ["clients"],
  CLIENT: (clientId) => ["clients", "one", clientId],
  CLIENT_MESSAGES: (clientId) => ["client-messages", clientId],

  // The portal guard always checks again, the workspace menu keeps its answer, so each has its own key
  PORTAL_ACCESS: ["portal-access"],
  PORTAL_MENU_LINK: ["portal-menu-link"],

  ACTIVITIES: ["activities"],
  ACTIVITIES_OF_CALENDAR_DAYS: (from, to) => ["activities", "calendar", from, to],
  ACTIVITIES_OF_PROJECT: (projectId) => ["activities", "project", projectId],
  ACTIVITIES_OF_CLIENT: (clientId) => ["activities", "client", clientId],
  ACTIVITIES_OF_PORTAL: ["activities", "portal"],

  ACTIVITY_MESSAGES: (projectId) => ["activity-messages", projectId],

  USER_SETTINGS: ["user-settings"],
};
