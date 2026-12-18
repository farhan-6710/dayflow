import { PRIORITY_LABELS, VENUE_LABELS } from "@/constants/client-activities/activityOptions";
import { buildMeetingPath } from "@/constants/routes/meetingRoutes";
import { formatActivityDateTime } from "@/utils/client-activities/formatActivityDateTime";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

/**
 * Turns tasks and meetings into list rows: title, status and a short meta line (when, plus priority or
 * venue). An open meeting also gets `joinPath`, the link to its video call. Client-wide lists also lead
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
      joinPath: isActivityOpen(item.status) ? buildMeetingPath(item.id) : null,
      source: { kind: "meeting", item },
    })),
  };
}
