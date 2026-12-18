// The first word says what a query holds. Pages load with the longer keys below; after a change,
// invalidate the short key (such as QUERY_KEYS.PROJECTS) to refresh every list and page that shows it.
export const QUERY_KEYS = {
  TASKS: ["tasks"],
  TASKS_OF_USER: (userId: string) => ["tasks", userId],

  TODOS: ["todos"],
  TODOS_OF_USER: (userId: string) => ["todos", userId],

  REMINDERS: ["reminders"],
  REMINDERS_OF_USER: (userId: string) => ["reminders", userId],

  NOTIFICATIONS: ["notifications"],
  NOTIFICATIONS_OF_USER: (userId: string) => ["notifications", userId],
  NOTIFICATIONS_COUNT: (userId: string) => ["notifications", userId, "count"],

  PROJECTS: ["projects"],
  PROJECTS_OF_USER: (userId: string) => ["projects", "user", userId],
  PROJECTS_OF_CLIENT: (clientId: string) => ["projects", "client", clientId],
  PROJECTS_OF_PORTAL: (userId: string) => ["projects", "portal", userId],
  PROJECT: (projectId: string) => ["projects", "one", projectId],

  NOTES: ["notes"],
  NOTES_OF_USER: (userId: string) => ["notes", "user", userId],
  NOTES_OF_PROJECT: (projectId: string) => ["notes", "project", projectId],
  NOTE: (noteId: string) => ["notes", "one", noteId],

  LINKS_OF_PROJECT: (projectId: string) => ["links", "project", projectId],
  LINKS_OF_NOTE: (noteId: string) => ["links", "note", noteId],

  CLIENTS: ["clients"],
  CLIENTS_OF_USER: (userId: string) => ["clients", "user", userId],
  CLIENT: (clientId: string) => ["clients", "one", clientId],
  CLIENT_MESSAGES: (clientId: string) => ["client-messages", clientId],

  // The portal guard always checks again, the workspace menu keeps its answer, so each has its own key
  PORTAL_ACCESS: (userId: string) => ["portal-access", userId],
  PORTAL_MENU_LINK: (userId: string) => ["portal-menu-link", userId],

  ACTIVITIES: ["activities"],
  ACTIVITIES_OF_PROJECT: (projectId: string) => ["activities", "project", projectId],
  ACTIVITIES_OF_CLIENT: (clientId: string) => ["activities", "client", clientId],
  ACTIVITIES_OF_PORTAL: (userId: string) => ["activities", "portal", userId],
  ACTIVITIES_OPEN_COUNT: (userId: string) => ["activities", "open-count", userId],

  USER_SETTINGS: (userId: string) => ["user-settings", userId],
};
