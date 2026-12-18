import { Calendar, CircleCheck, ListTodo, Phone } from "lucide-react";

import SummaryStats from "@/components/shared/SummaryStats";
import type { ClientActivities } from "@/types/client-activities/clientActivity";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

type ActivitySummaryStatsProps = {
  /** Undefined until the activities have loaded */
  activities: ClientActivities | undefined;
};

// The totals at the top of a project or client page
export default function ActivitySummaryStats({ activities }: ActivitySummaryStatsProps) {
  const tasks = activities?.tasks ?? [];
  const openTasks = tasks.filter((task) => isActivityOpen(task.status));

  return (
    <SummaryStats
      isLoading={!activities}
      items={[
        { id: "open", label: "Open Tasks", value: openTasks.length, icon: ListTodo },
        { id: "completed", label: "Completed", value: tasks.length - openTasks.length, icon: CircleCheck },
        { id: "meetings", label: "Meetings", value: activities?.meetings.length ?? 0, icon: Calendar },
        { id: "calls", label: "Calls", value: activities?.calls.length ?? 0, icon: Phone },
      ]}
    />
  );
}
