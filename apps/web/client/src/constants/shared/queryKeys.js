// The first word says what a query holds. Pages load with the longer keys below; after a change,
// invalidate the short key (such as QUERY_KEYS.PROJECTS) to refresh every list and page that shows it.
export const QUERY_KEYS = {
  TASKS: ["tasks"],
  TASKS_OF_USER: (userId) => ["tasks", userId],

  TODOS: ["todos"],
  TODOS_OF_USER: (userId) => ["todos", userId],

  REMINDERS: ["reminders"],
  REMINDERS_OF_USER: (userId) => ["reminders", userId],

  NOTIFICATIONS: ["notifications"],
  NOTIFICATIONS_OF_USER: (userId) => ["notifications", userId],
  NOTIFICATIONS_COUNT: (userId) => ["notifications", userId, "count"],

  PROJECTS: ["projects"],
  PROJECTS_OF_USER: (userId) => ["projects", "user", userId],
  PROJECTS_OF_CLIENT: (clientId) => ["projects", "client", clientId],
  PROJECTS_OF_PORTAL: (userId) => ["projects", "portal", userId],
  PROJECT: (projectId) => ["projects", "one", projectId],

  NOTES: ["notes"],
  NOTES_OF_USER: (userId) => ["notes", "user", userId],
  NOTES_OF_PROJECT: (projectId) => ["notes", "project", projectId],
  NOTE: (noteId) => ["notes", "one", noteId],

  LINKS_OF_PROJECT: (projectId) => ["links", "project", projectId],
  LINKS_OF_NOTE: (noteId) => ["links", "note", noteId],

  CLIENTS: ["clients"],
  CLIENTS_OF_USER: (userId) => ["clients", "user", userId],
  CLIENT: (clientId) => ["clients", "one", clientId],
  CLIENT_MESSAGES: (clientId) => ["client-messages", clientId],

  // The portal guard always checks again, the workspace menu keeps its answer, so each has its own key
  PORTAL_ACCESS: (userId) => ["portal-access", userId],
  PORTAL_MENU_LINK: (userId) => ["portal-menu-link", userId],

  ACTIVITIES: ["activities"],
  ACTIVITIES_OF_PROJECT: (projectId) => ["activities", "project", projectId],
  ACTIVITIES_OF_CLIENT: (clientId) => ["activities", "client", clientId],
  ACTIVITIES_OF_PORTAL: (userId) => ["activities", "portal", userId],
  ACTIVITIES_OPEN_COUNT: (userId) => ["activities", "open-count", userId],

  USER_SETTINGS: (userId) => ["user-settings", userId],
};
