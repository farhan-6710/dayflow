import type { ActivityKind } from "@/types/client-activities/activityRow";
import type {
  ClientActivityMeetingVenue,
  ClientActivityPriority,
  ClientActivityStatus,
} from "@/types/client-activities/clientActivity";

export const STATUS_LABELS: Record<ClientActivityStatus, string> = {
  pending: "Pending",
  in_progress: "In progress",
  completed: "Completed",
};

export const PRIORITY_LABELS: Record<ClientActivityPriority, string> = {
  low: "Low",
  medium: "Medium",
  high: "High",
};

export const VENUE_LABELS: Record<ClientActivityMeetingVenue, string> = {
  client_location: "Client location",
  in_office: "In office",
  online: "Online",
};

export const ACTIVITY_STATUS_OPTIONS: { value: ClientActivityStatus; label: string }[] = [
  { value: "pending", label: STATUS_LABELS.pending },
  { value: "in_progress", label: STATUS_LABELS.in_progress },
  { value: "completed", label: STATUS_LABELS.completed },
];

export const ACTIVITY_PRIORITY_OPTIONS: { value: ClientActivityPriority; label: string }[] = [
  { value: "low", label: PRIORITY_LABELS.low },
  { value: "medium", label: PRIORITY_LABELS.medium },
  { value: "high", label: PRIORITY_LABELS.high },
];

export const ACTIVITY_VENUE_OPTIONS: { value: ClientActivityMeetingVenue; label: string }[] = [
  { value: "client_location", label: VENUE_LABELS.client_location },
  { value: "in_office", label: VENUE_LABELS.in_office },
  { value: "online", label: VENUE_LABELS.online },
];

/** How each kind of activity is named on screen. */
export const ACTIVITY_LABELS: Record<ActivityKind, { tab: string; singular: string; plural: string }> = {
  task: { tab: "Tasks", singular: "Task", plural: "tasks" },
  meeting: { tab: "Meetings", singular: "Meeting", plural: "meetings" },
  call: { tab: "Calls", singular: "Call", plural: "calls" },
};

/** Placeholder cells for the activity list skeleton. */
export const ACTIVITY_SKELETON_CELLS = [["An activity title goes here", "Project, date and time, priority"], "In progress"];
