import { Calendar, CalendarCheck, CircleCheck, ListTodo } from "lucide-react";

import IconTile from "@/components/shared/IconTile";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

// The totals at the top of a project or client page, as a compact row
// activities: undefined until the activities have loaded
export default function ActivitySummaryStats({ activities }) {
  const tasks = activities?.tasks ?? [];
  const meetings = activities?.meetings ?? [];
  const openTasks = tasks.filter((task) => isActivityOpen(task.status));
  const openMeetings = meetings.filter((meeting) => isActivityOpen(meeting.status));
  // tone: the icon's colour, see IconTile
  const items = [
    { id: "open", label: "Open Tasks", value: openTasks.length, icon: ListTodo, tone: "brand" },
    { id: "completed", label: "Completed Tasks", value: tasks.length - openTasks.length, icon: CircleCheck, tone: "success" },
    { id: "open-meetings", label: "Open Meetings", value: openMeetings.length, icon: Calendar, tone: "brand" },
    { id: "held", label: "Completed Meetings", value: meetings.length - openMeetings.length, icon: CalendarCheck, tone: "success" },
  ];

  return (
    <LoadingSkeleton loading={!activities}>
      <div className="grid min-w-0 grid-cols-2 gap-3 sm:gap-4 xl:grid-cols-4">
        {items.map(({ id, label, value, icon, tone }) => (
          <FadeIn key={id} className={cn(panelClassName, "flex min-w-0 items-center gap-3 p-3 sm:p-4")}>
            <IconTile icon={icon} tone={tone} className="hidden size-11 sm:flex" />
            <div className="flex min-w-0 flex-1 flex-col gap-1">
              <p className="truncate text-sm text-muted-foreground">{label}</p>
              <p className="min-w-10 text-2xl leading-tight tabular-nums">{value}</p>
            </div>
          </FadeIn>
        ))}
      </div>
    </LoadingSkeleton>
  );
}
