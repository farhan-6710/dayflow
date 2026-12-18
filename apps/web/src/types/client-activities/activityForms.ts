import type {
  ClientActivityMeetingVenue,
  ClientActivityPriority,
  ClientActivityStatus,
} from "@/types/client-activities/clientActivity";

/** What each activity form holds while it is being filled in */
export type ActivityCommonForm = {
  projectId: string;
  title: string;
  description: string;
  status: ClientActivityStatus;
};

export type ActivityTaskForm = ActivityCommonForm & {
  priority: ClientActivityPriority;
  etaDate: string;
  etaTime: string;
};

export type ActivityMeetingForm = ActivityCommonForm & {
  venue: ClientActivityMeetingVenue;
  fromDate: string;
  fromTime: string;
  toDate: string;
  toTime: string;
};

export type ActivityCallForm = ActivityCommonForm & {
  startDate: string;
  startTime: string;
  durationMinutes: string;
};
