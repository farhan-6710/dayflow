import { CalendarRange } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import PanelLink from "@/components/shared/PanelLink";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import { WORKSPACE_TASKS_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { Task } from "@/types/tasks/task";
import { getWeeklyInsights } from "@/utils/dashboard/weeklyInsights";

type WeeklyInsightsCardProps = {
  isLoading: boolean;
  tasks: Task[];
};

export default function WeeklyInsightsCard({ isLoading, tasks }: WeeklyInsightsCardProps) {
  const insights = getWeeklyInsights(tasks);

  const rows = [
    { label: "Completed this week", value: insights.completedThisWeek },
    { label: "Completed last week", value: insights.completedLastWeek },
    { label: "Due this week", value: insights.dueThisWeek },
    { label: "Busiest day", value: insights.busiestDay ?? "None yet" },
  ];

  return (
    <Phantom loading={isLoading}>
      <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
        <PanelHeading
          icon={CalendarRange}
          title="Weekly insights"
          action={<PanelLink to={WORKSPACE_TASKS_CALENDAR_PATH}>View tasks</PanelLink>}
        />
        <dl className="mt-3 divide-y divide-border text-sm">
          {rows.map((row) => (
            <div key={row.label} className="flex items-center justify-between gap-3 py-2">
              <dt className="text-muted-foreground">{row.label}</dt>
              <dd className="tabular-nums">{row.value}</dd>
            </div>
          ))}
        </dl>
      </Reveal>
    </Phantom>
  );
}
