import type { ActivityKind } from "@/features/workspace/client-activities/types/components";
import type {
  ClientActivityMeetingVenue,
  ClientActivityPriority,
  ClientActivityStatus,
} from "@/features/workspace/client-activities/types/types";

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

function toOptions<T extends string>(labels: Record<T, string>) {
  return (Object.keys(labels) as T[]).map((value) => ({ value, label: labels[value] }));
}

export const statusOptions = toOptions(STATUS_LABELS);
export const priorityOptions = toOptions(PRIORITY_LABELS);
export const venueOptions = toOptions(VENUE_LABELS);

/** The three activity types, as tabs. */
export const ACTIVITY_TABS: { kind: ActivityKind; label: string; singular: string; plural: string }[] = [
  { kind: "task", label: "Tasks", singular: "Task", plural: "tasks" },
  { kind: "meeting", label: "Meetings", singular: "Meeting", plural: "meetings" },
  { kind: "call", label: "Calls", singular: "Call", plural: "calls" },
];

/** Placeholder cells for the activity list skeleton. */
export const ACTIVITY_SKELETON_CELLS = [["An activity title goes here", "Project, date and time, priority"], "In progress"];
