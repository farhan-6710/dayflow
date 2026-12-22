import { format } from "date-fns";

import { PRIORITY_LABELS, VENUE_LABELS } from "@/constants/client-activities/activityOptions";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";
import { parseDateValue } from "@/utils/shared/dateValue";

// "2026-12-18" and "10:00 AM" become "Dec 18, 2026 · 10:00 AM"
function formatActivityDateTime(date, time) {
  const parsed = parseDateValue(date);
  return `${parsed ? format(parsed, "MMM d, yyyy") : date} · ${time}`;
}

/**
 * Turns tasks and meetings into list rows: title, status and a short meta line (when, plus priority or
 * venue). An open meeting with a Google Meet link also gets `meetLink`. Client-wide lists also lead
 * the meta with the project name.
 */
export function buildActivityRows(activities, showProject) {
  const withProject = (name, meta) => (showProject && name ? [name, ...meta] : meta);
  return {
    task: (activities?.tasks ?? []).map((item) => ({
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
    meeting: (activities?.meetings ?? []).map((item) => ({
      id: item.id,
      title: item.title,
      status: item.status,
      raisedBy: item.raised_by,
      meta: withProject(item.project_name, [formatActivityDateTime(item.from_date, item.from_time), VENUE_LABELS[item.venue]]),
      meetLink: isActivityOpen(item.status) ? item.meet_link : null,
      source: { kind: "meeting", item },
    })),
  };
}
