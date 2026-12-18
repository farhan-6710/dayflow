import { format } from "date-fns";

import { PRIORITY_LABELS, VENUE_LABELS } from "@/constants/client-activities/activityOptions";
import type { ActivityListRow, ActivityRows } from "@/types/client-activities/activityRow";
import type { ClientActivities } from "@/types/client-activities/clientActivity";
import { parseDateValue } from "@/utils/shared/dateValue";

function formatActivityDateTime(date: string, time: string): string {
  const parsed = parseDateValue(date);
  return `${parsed ? format(parsed, "MMM d, yyyy") : date} · ${time}`;
}

/**
 * Turns tasks, meetings and calls into list rows: title, status and a short meta line (when, plus
 * priority, venue or length). Client-wide lists also lead the meta with the project name.
 */
export function buildActivityRows(activities: ClientActivities | undefined, showProject: boolean): ActivityRows {
  const withProject = (name: string | undefined, meta: string[]) => (showProject && name ? [name, ...meta] : meta);
  return {
    task: (activities?.tasks ?? []).map((item): ActivityListRow => ({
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
    meeting: (activities?.meetings ?? []).map((item): ActivityListRow => ({
      id: item.id,
      title: item.title,
      status: item.status,
      raisedBy: item.raised_by,
      meta: withProject(item.project_name, [formatActivityDateTime(item.from_date, item.from_time), VENUE_LABELS[item.venue]]),
      source: { kind: "meeting", item },
    })),
    call: (activities?.calls ?? []).map((item): ActivityListRow => ({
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
