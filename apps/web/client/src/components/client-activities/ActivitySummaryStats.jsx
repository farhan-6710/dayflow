import { Calendar, CalendarCheck, CircleCheck, ListTodo } from "lucide-react";

import SummaryStats from "@/components/shared/SummaryStats";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

// The totals at the top of a project or client page
// activities: undefined until the activities have loaded
export default function ActivitySummaryStats({ activities }) {
  const tasks = activities?.tasks ?? [];
  const meetings = activities?.meetings ?? [];
  const openTasks = tasks.filter((task) => isActivityOpen(task.status));
  const openMeetings = meetings.filter((meeting) => isActivityOpen(meeting.status));

  return (
    <SummaryStats
      isLoading={!activities}
      items={[
        { id: "open", label: "Open Tasks", value: openTasks.length, icon: ListTodo, tone: "brand" },
        { id: "completed", label: "Completed Tasks", value: tasks.length - openTasks.length, icon: CircleCheck, tone: "success" },
        { id: "open-meetings", label: "Open Meetings", value: openMeetings.length, icon: Calendar, tone: "brand" },
        { id: "held", label: "Completed Meetings", value: meetings.length - openMeetings.length, icon: CalendarCheck, tone: "success" },
      ]}
    />
  );
}
