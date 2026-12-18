// Backend base URL comes from client/.env (see .env.example).
const BASE = import.meta.env.VITE_API_URL || "http://localhost:4000";

export const REQUEST_TYPE = {
  GET: "get",
  POST: "post",
  PUT: "put",
  PATCH: "patch",
  DELETE: "delete",
};

export const API_URL = {
  // Profile and settings
  GET_PROFILE: { url: `${BASE}/profile`, type: REQUEST_TYPE.GET },
  UPDATE_PROFILE: { url: `${BASE}/profile`, type: REQUEST_TYPE.PUT },
  GET_SETTINGS: { url: `${BASE}/profile/settings`, type: REQUEST_TYPE.GET },
  UPDATE_SETTINGS: { url: `${BASE}/profile/settings`, type: REQUEST_TYPE.PUT },

  // Tasks
  GET_TASKS: { url: `${BASE}/tasks`, type: REQUEST_TYPE.GET },
  CREATE_TASK: { url: `${BASE}/tasks`, type: REQUEST_TYPE.POST },
  UPDATE_TASK: { url: `${BASE}/tasks`, type: REQUEST_TYPE.PUT },
  REORDER_TASKS: { url: `${BASE}/tasks/order`, type: REQUEST_TYPE.PUT },
  DELETE_TASK: { url: `${BASE}/tasks`, type: REQUEST_TYPE.DELETE },

  // Todos
  GET_TODOS: { url: `${BASE}/todos`, type: REQUEST_TYPE.GET },
  CREATE_TODO: { url: `${BASE}/todos`, type: REQUEST_TYPE.POST },
  UPDATE_TODO: { url: `${BASE}/todos`, type: REQUEST_TYPE.PUT },
  UPDATE_TODO_STATUS: { url: `${BASE}/todos`, type: REQUEST_TYPE.PATCH },
  REORDER_TODOS: { url: `${BASE}/todos/order`, type: REQUEST_TYPE.PUT },
  DELETE_TODO: { url: `${BASE}/todos`, type: REQUEST_TYPE.DELETE },

  // Reminders
  GET_REMINDERS: { url: `${BASE}/reminders`, type: REQUEST_TYPE.GET },
  CREATE_REMINDER: { url: `${BASE}/reminders`, type: REQUEST_TYPE.POST },
  UPDATE_REMINDER: { url: `${BASE}/reminders`, type: REQUEST_TYPE.PUT },
  DELETE_REMINDER: { url: `${BASE}/reminders`, type: REQUEST_TYPE.DELETE },

  // Notifications
  GET_NOTIFICATIONS: { url: `${BASE}/notifications`, type: REQUEST_TYPE.GET },
  GET_NOTIFICATIONS_COUNT: { url: `${BASE}/notifications/count`, type: REQUEST_TYPE.GET },
  GET_REMINDER_SENT: { url: `${BASE}/notifications/reminder-sent`, type: REQUEST_TYPE.GET },
  CREATE_NOTIFICATION: { url: `${BASE}/notifications`, type: REQUEST_TYPE.POST },
  MARK_NOTIFICATION_READ: { url: `${BASE}/notifications`, type: REQUEST_TYPE.PATCH },

  // Clients. Portal access is at /clients/:id/portal-access
  GET_CLIENTS: { url: `${BASE}/clients`, type: REQUEST_TYPE.GET },
  GET_CLIENT: { url: `${BASE}/clients`, type: REQUEST_TYPE.GET },
  CREATE_CLIENT: { url: `${BASE}/clients`, type: REQUEST_TYPE.POST },
  UPDATE_CLIENT: { url: `${BASE}/clients`, type: REQUEST_TYPE.PUT },
  DELETE_CLIENT: { url: `${BASE}/clients`, type: REQUEST_TYPE.DELETE },
  GIVE_PORTAL_ACCESS: { url: `${BASE}/clients`, type: REQUEST_TYPE.PUT },
  REMOVE_PORTAL_ACCESS: { url: `${BASE}/clients`, type: REQUEST_TYPE.DELETE },

  // Messages on a client's page
  GET_CLIENT_MESSAGES: { url: `${BASE}/client-messages`, type: REQUEST_TYPE.GET },
  CREATE_CLIENT_MESSAGE: { url: `${BASE}/client-messages`, type: REQUEST_TYPE.POST },
  UPDATE_CLIENT_MESSAGE: { url: `${BASE}/client-messages`, type: REQUEST_TYPE.PUT },
  DELETE_CLIENT_MESSAGE: { url: `${BASE}/client-messages`, type: REQUEST_TYPE.DELETE },

  // Projects
  GET_PROJECTS: { url: `${BASE}/projects`, type: REQUEST_TYPE.GET },
  GET_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.GET },
  CREATE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.POST },
  UPDATE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.PUT },
  UPDATE_PROJECT_STATUS: { url: `${BASE}/projects`, type: REQUEST_TYPE.PATCH },
  REORDER_PROJECTS: { url: `${BASE}/projects/order`, type: REQUEST_TYPE.PUT },
  DELETE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.DELETE },

  // Project links
  GET_PROJECT_LINKS: { url: `${BASE}/project-links`, type: REQUEST_TYPE.GET },
  CREATE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.POST },
  UPDATE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.PUT },
  DELETE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.DELETE },

  // Notes
  GET_NOTES: { url: `${BASE}/notes`, type: REQUEST_TYPE.GET },
  GET_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.GET },
  CREATE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.POST },
  UPDATE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.PUT },
  REORDER_NOTES: { url: `${BASE}/notes/order`, type: REQUEST_TYPE.PUT },
  DELETE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.DELETE },

  // Note links
  GET_NOTE_LINKS: { url: `${BASE}/note-links`, type: REQUEST_TYPE.GET },
  CREATE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.POST },
  UPDATE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.PUT },
  DELETE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.DELETE },

  // Client activities
  GET_ACTIVITIES: { url: `${BASE}/activities`, type: REQUEST_TYPE.GET },
  GET_OPEN_ACTIVITIES_COUNT: { url: `${BASE}/activities/open-count`, type: REQUEST_TYPE.GET },
  CREATE_ACTIVITY_TASK: { url: `${BASE}/activity-tasks`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_TASK: { url: `${BASE}/activity-tasks`, type: REQUEST_TYPE.PUT },
  UPDATE_ACTIVITY_TASK_STATUS: { url: `${BASE}/activity-tasks`, type: REQUEST_TYPE.PATCH },
  DELETE_ACTIVITY_TASK: { url: `${BASE}/activity-tasks`, type: REQUEST_TYPE.DELETE },
  CREATE_ACTIVITY_MEETING: { url: `${BASE}/activity-meetings`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_MEETING: { url: `${BASE}/activity-meetings`, type: REQUEST_TYPE.PUT },
  UPDATE_ACTIVITY_MEETING_STATUS: { url: `${BASE}/activity-meetings`, type: REQUEST_TYPE.PATCH },
  DELETE_ACTIVITY_MEETING: { url: `${BASE}/activity-meetings`, type: REQUEST_TYPE.DELETE },
  CREATE_ACTIVITY_CALL: { url: `${BASE}/activity-calls`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_CALL: { url: `${BASE}/activity-calls`, type: REQUEST_TYPE.PUT },
  UPDATE_ACTIVITY_CALL_STATUS: { url: `${BASE}/activity-calls`, type: REQUEST_TYPE.PATCH },
  DELETE_ACTIVITY_CALL: { url: `${BASE}/activity-calls`, type: REQUEST_TYPE.DELETE },

  // Client portal
  LINK_PORTAL_USER: { url: `${BASE}/portal/link`, type: REQUEST_TYPE.POST },
  GET_PORTAL_PROJECTS: { url: `${BASE}/portal/projects`, type: REQUEST_TYPE.GET },
  GET_PORTAL_ACTIVITIES: { url: `${BASE}/portal/activities`, type: REQUEST_TYPE.GET },
};
