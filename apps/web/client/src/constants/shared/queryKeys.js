// The name of each list loaded from the server. The first word says what it holds, so after a change,
// invalidating the short key (such as QUERY_KEYS.PROJECTS) refreshes every list and page that shows it.
// Keys need no user id: AuthProvider clears everything when another person signs in.
export const QUERY_KEYS = {
  TASKS: ["tasks"],

  TODOS: ["todos"],

  REMINDERS: ["reminders"],

  NOTIFICATIONS: ["notifications"],
  NOTIFICATIONS_COUNT: ["notifications", "count"],

  PROJECTS: ["projects"],
  PROJECTS_OF_CLIENT: (clientId) => ["projects", "client", clientId],
  PROJECTS_OF_PORTAL: ["projects", "portal"],
  PROJECT: (projectId) => ["projects", "one", projectId],

  NOTES: ["notes"],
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
  ACTIVITIES_OF_PROJECT: (projectId) => ["activities", "project", projectId],
  ACTIVITIES_OF_CLIENT: (clientId) => ["activities", "client", clientId],
  ACTIVITIES_OF_PORTAL: ["activities", "portal"],
  ACTIVITIES_OPEN_COUNT: ["activities", "open-count"],

  ACTIVITY_MEETING: (meetingId) => ["activity-meeting", meetingId],
  ACTIVITY_MESSAGES: (projectId) => ["activity-messages", projectId],

  USER_SETTINGS: ["user-settings"],
};
