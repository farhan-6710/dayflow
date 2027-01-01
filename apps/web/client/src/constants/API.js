// The HTTP methods used in constants/API.js
const REQUEST_TYPE = { GET: "get", POST: "post", PUT: "put", PATCH: "patch", DELETE: "delete" };

// Backend base URL comes from client/.env (see .env.example).
export const BASE = import.meta.env.VITE_API_URL || "http://localhost:4000";

export const API_URL = {
  // Login
  LOGIN: { url: `${BASE}/auth/login`, type: REQUEST_TYPE.POST },
  SIGNUP: { url: `${BASE}/auth/signup`, type: REQUEST_TYPE.POST },
  START_GOOGLE_LOGIN: { url: `${BASE}/auth/google`, type: REQUEST_TYPE.POST },
  EXCHANGE_CODE: { url: `${BASE}/auth/exchange`, type: REQUEST_TYPE.POST },
  REFRESH_SESSION: { url: `${BASE}/auth/refresh`, type: REQUEST_TYPE.POST },
  LOGOUT: { url: `${BASE}/auth/logout`, type: REQUEST_TYPE.POST },
  GET_USER: { url: `${BASE}/auth/user`, type: REQUEST_TYPE.GET },
  REQUEST_PASSWORD_RESET: { url: `${BASE}/auth/password-reset`, type: REQUEST_TYPE.POST },
  UPDATE_PASSWORD: { url: `${BASE}/auth/password`, type: REQUEST_TYPE.PUT },
  UPDATE_EMAIL: { url: `${BASE}/auth/email`, type: REQUEST_TYPE.PUT },
  DELETE_ACCOUNT: { url: `${BASE}/auth/account`, type: REQUEST_TYPE.DELETE },

  // Profile and settings
  GET_PROFILE: { url: `${BASE}/profile`, type: REQUEST_TYPE.GET },
  UPDATE_PROFILE: { url: `${BASE}/profile`, type: REQUEST_TYPE.PUT },
  GET_SETTINGS: { url: `${BASE}/profile/settings`, type: REQUEST_TYPE.GET },
  UPDATE_SETTINGS: { url: `${BASE}/profile/settings`, type: REQUEST_TYPE.PUT },
  GET_ASSISTANT_KEY: { url: `${BASE}/profile/assistant-key`, type: REQUEST_TYPE.GET },
  UPDATE_ASSISTANT_KEY: { url: `${BASE}/profile/assistant-key`, type: REQUEST_TYPE.PUT },
  DELETE_ASSISTANT_KEY: { url: `${BASE}/profile/assistant-key`, type: REQUEST_TYPE.DELETE },

  // What the dashboard and Analytics show
  GET_DASHBOARD_STATS: { url: `${BASE}/dashboard-stats`, type: REQUEST_TYPE.GET },
  GET_TASK_COMPLETION: { url: `${BASE}/task-completion`, type: REQUEST_TYPE.GET },
  GET_WEEKLY_INSIGHTS: { url: `${BASE}/weekly-insights`, type: REQUEST_TYPE.GET },
  GET_ACTIVITY_SNAPSHOT: { url: `${BASE}/activity-snapshot`, type: REQUEST_TYPE.GET },
  GET_ANALYTICS_STATS: { url: `${BASE}/analytics-stats`, type: REQUEST_TYPE.GET },

  // Tasks
  GET_TASKS: { url: `${BASE}/tasks`, type: REQUEST_TYPE.GET },
  SEARCH_TASKS: { url: `${BASE}/tasks/search`, type: REQUEST_TYPE.GET },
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

  // Projects and their links
  GET_PROJECTS: { url: `${BASE}/projects`, type: REQUEST_TYPE.GET },
  GET_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.GET },
  CREATE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.POST },
  UPDATE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.PUT },
  UPDATE_PROJECT_STATUS: { url: `${BASE}/projects`, type: REQUEST_TYPE.PATCH },
  REORDER_PROJECTS: { url: `${BASE}/projects/order`, type: REQUEST_TYPE.PUT },
  DELETE_PROJECT: { url: `${BASE}/projects`, type: REQUEST_TYPE.DELETE },
  GET_PROJECT_LINKS: { url: `${BASE}/project-links`, type: REQUEST_TYPE.GET },
  CREATE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.POST },
  UPDATE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.PUT },
  DELETE_PROJECT_LINK: { url: `${BASE}/project-links`, type: REQUEST_TYPE.DELETE },

  // Notes, with their links and images
  GET_NOTES: { url: `${BASE}/notes`, type: REQUEST_TYPE.GET },
  SEARCH_NOTES: { url: `${BASE}/notes/search`, type: REQUEST_TYPE.GET },
  GET_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.GET },
  CREATE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.POST },
  UPDATE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.PUT },
  REORDER_NOTES: { url: `${BASE}/notes/order`, type: REQUEST_TYPE.PUT },
  DELETE_NOTE: { url: `${BASE}/notes`, type: REQUEST_TYPE.DELETE },
  GET_NOTE_LINKS: { url: `${BASE}/note-links`, type: REQUEST_TYPE.GET },
  CREATE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.POST },
  UPDATE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.PUT },
  DELETE_NOTE_LINK: { url: `${BASE}/note-links`, type: REQUEST_TYPE.DELETE },
  CREATE_NOTE_IMAGE: { url: `${BASE}/note-images`, type: REQUEST_TYPE.POST },

  // Client activities. A status change or a delete adds /tasks or /meetings
  GET_ACTIVITIES: { url: `${BASE}/activities`, type: REQUEST_TYPE.GET },
  CREATE_ACTIVITY_TASK: { url: `${BASE}/activities/tasks`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_TASK: { url: `${BASE}/activities/tasks`, type: REQUEST_TYPE.PUT },
  CREATE_ACTIVITY_MEETING: { url: `${BASE}/activities/meetings`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_MEETING: { url: `${BASE}/activities/meetings`, type: REQUEST_TYPE.PUT },
  UPDATE_ACTIVITY_STATUS: { url: `${BASE}/activities`, type: REQUEST_TYPE.PATCH },
  DELETE_ACTIVITY: { url: `${BASE}/activities`, type: REQUEST_TYPE.DELETE },

  // The chat of a project
  GET_ACTIVITY_MESSAGES: { url: `${BASE}/activities/messages`, type: REQUEST_TYPE.GET },
  CREATE_ACTIVITY_MESSAGE: { url: `${BASE}/activities/messages`, type: REQUEST_TYPE.POST },
  UPDATE_ACTIVITY_MESSAGE: { url: `${BASE}/activities/messages`, type: REQUEST_TYPE.PUT },
  REACT_TO_ACTIVITY_MESSAGE: { url: `${BASE}/activities/messages`, type: REQUEST_TYPE.PUT },
  DELETE_ACTIVITY_MESSAGE: { url: `${BASE}/activities/messages`, type: REQUEST_TYPE.DELETE },

  // Client portal
  CHECK_PORTAL_ACCESS: { url: `${BASE}/portal-access`, type: REQUEST_TYPE.POST },
  GET_PORTAL_PROJECTS: { url: `${BASE}/portal/projects`, type: REQUEST_TYPE.GET },
  GET_PORTAL_ACTIVITIES: { url: `${BASE}/portal/activities`, type: REQUEST_TYPE.GET },
  GET_PORTAL_TASKS: { url: `${BASE}/portal/tasks`, type: REQUEST_TYPE.GET },

  // Assistant
  ASK_ASSISTANT: { url: `${BASE}/assistant`, type: REQUEST_TYPE.POST },
};
