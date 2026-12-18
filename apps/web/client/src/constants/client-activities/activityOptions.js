export const STATUS_LABELS = {
  pending: "Pending",
  in_progress: "In progress",
  completed: "Completed",
};

export const PRIORITY_LABELS = {
  low: "Low",
  medium: "Medium",
  high: "High",
};

export const VENUE_LABELS = {
  client_location: "Client location",
  in_office: "In office",
  online: "Online",
};

export const ACTIVITY_STATUS_OPTIONS = [
  { value: "pending", label: STATUS_LABELS.pending },
  { value: "in_progress", label: STATUS_LABELS.in_progress },
  { value: "completed", label: STATUS_LABELS.completed },
];

export const ACTIVITY_PRIORITY_OPTIONS = [
  { value: "low", label: PRIORITY_LABELS.low },
  { value: "medium", label: PRIORITY_LABELS.medium },
  { value: "high", label: PRIORITY_LABELS.high },
];

export const ACTIVITY_VENUE_OPTIONS = [
  { value: "client_location", label: VENUE_LABELS.client_location },
  { value: "in_office", label: VENUE_LABELS.in_office },
  { value: "online", label: VENUE_LABELS.online },
];

/** How each kind of activity is named on screen. */
export const ACTIVITY_LABELS = {
  task: { tab: "Tasks", singular: "Task", plural: "tasks" },
  meeting: { tab: "Meetings", singular: "Meeting", plural: "meetings" },
  chat: { tab: "Chat" },
};

/** The reactions of the chat. The server accepts only these (`activityMessagesController.js`). */
export const CHAT_REACTIONS = [
  { emoji: "👍", label: "thumbs up" },
  { emoji: "❤️", label: "heart" },
  { emoji: "😂", label: "laughing" },
  { emoji: "🎉", label: "party" },
  { emoji: "👀", label: "eyes" },
  { emoji: "🙏", label: "thank you" },
];

/** Placeholder cells for the activity list skeleton. */
export const ACTIVITY_SKELETON_CELLS = [["An activity title goes here", "Project, date and time, priority"], "In progress"];
