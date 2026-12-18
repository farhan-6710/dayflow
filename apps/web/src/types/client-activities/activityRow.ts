import type {
  ClientActivityStatus,
  ClientActivityTask,
  ClientActivityMeeting,
  ClientActivityCall,
  ClientActivityRaisedBy,
} from "@/types/client-activities/clientActivity";

export type ActivityKind = "task" | "meeting" | "call";

export type ActivityItem =
  | { kind: "task"; item: ClientActivityTask }
  | { kind: "meeting"; item: ClientActivityMeeting }
  | { kind: "call"; item: ClientActivityCall };

export type ActivityListRow = {
  id: string;
  title: string;
  status: ClientActivityStatus;
  raisedBy: ClientActivityRaisedBy;
  meta: string[];
  source: ActivityItem;
};

export type ActivityRows = Record<ActivityKind, ActivityListRow[]>;
