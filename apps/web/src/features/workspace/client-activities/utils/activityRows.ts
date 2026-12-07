import { format } from "date-fns";

import { PRIORITY_LABELS, VENUE_LABELS } from "@/features/workspace/client-activities/constants/activityOptions";
import type { ActivityListRow } from "@/features/workspace/client-activities/types/components";
import type {
  ClientActivityCall,
  ClientActivityMeeting,
  ClientActivityTask,
} from "@/features/workspace/client-activities/types/types";
import { parseDateValue } from "@/shared/utils/dateValue";

type ActivityLists = { tasks: ClientActivityTask[]; meetings: ClientActivityMeeting[]; calls: ClientActivityCall[] };

function formatActivityDateTime(date: string, time: string): string {
  const parsed = parseDateValue(date);
  return `${parsed ? format(parsed, "MMM d, yyyy") : date} · ${time}`;
}

/**
 * Turns tasks, meetings and calls into list rows: title, status and a short meta line (when, plus
 * priority, venue or length). Client-wide lists also lead the meta with the project name.
 */
export function buildActivityRows(lists: ActivityLists | null, showProject: boolean) {
  const withProject = (name: string | undefined, meta: string[]) => (showProject && name ? [name, ...meta] : meta);
  return {
    task: (lists?.tasks ?? []).map((item): ActivityListRow => ({
      id: item.id,
      title: item.title,
      status: item.status,
      raisedBy: item.raised_by,
      meta: withProject(item.project_name, [
        formatActivityDateTime(item.eta_date, item.eta_time),
        `${PRIORITY_LABELS[item.priority]} priority`,
      ]),
      source: { kind: "task", item },
    })),
    meeting: (lists?.meetings ?? []).map((item): ActivityListRow => ({
      id: item.id,
      title: item.title,
      status: item.status,
      raisedBy: item.raised_by,
      meta: withProject(item.project_name, [formatActivityDateTime(item.from_date, item.from_time), VENUE_LABELS[item.venue]]),
      source: { kind: "meeting", item },
    })),
    call: (lists?.calls ?? []).map((item): ActivityListRow => ({
      id: item.id,
      title: item.title,
      status: item.status,
      raisedBy: item.raised_by,
      meta: withProject(item.project_name, [
        formatActivityDateTime(item.start_date, item.start_time),
        `${item.duration_minutes} min`,
      ]),
      source: { kind: "call", item },
    })),
  };
}
