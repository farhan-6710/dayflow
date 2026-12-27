import { CalendarClock, CircleCheck, Hourglass, Layers } from "lucide-react";

import StatsCards from "@/components/shared/StatsCards";
import { WORKSPACE_PROJECTS_MANAGEMENT_PATH, WORKSPACE_MY_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import { formatDateFilterLabel } from "@/utils/shared/dateFilters";

// The "+2 vs last week" part of a card. Going up is good for some cards and bad for others
const getTrend = (change, upIsGood) => ({
  delta: change > 0 ? `+${change}` : `${change}`,
  deltaLabel: "vs last week",
  trend: change === 0 || change > 0 === upIsGood ? "positive" : "negative",
});

// A period reads as words ("this month"), a custom range keeps its capitalised dates
const getPeriodText = (filter) => {
  if (filter.mode === "all") return "all time";
  const label = formatDateFilterLabel(filter);
  return filter.mode === "period" ? label.toLowerCase() : label;
};

// Shown under the skeleton while the numbers load
const NO_STATS = {
  total_tasks: 0,
  pending_tasks: 0,
  overdue_tasks: 0,
  completed_tasks: 0,
  total_projects: 0,
  active_projects: 0,
  pending_tasks_vs_last_week: 0,
  overdue_tasks_vs_last_week: 0,
  completed_tasks_vs_last_week: 0,
  projects_vs_last_week: 0,
};

// The number cards on the dashboard, for the chosen period
export default function DashboardStats({ isLoading, stats = NO_STATS, filter }) {
  const period = getPeriodText(filter);

  return (
    <StatsCards
      isLoading={isLoading}
      tab={period}
      cards={[
        {
          id: "pending",
          label: "Pending tasks",
          value: `${stats.pending_tasks}/${stats.total_tasks}`,
          description: `Still to do, ${period}`,
          icon: Hourglass,
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(stats.pending_tasks_vs_last_week, false),
        },
        {
          id: "overdue",
          label: "Overdue tasks",
          value: `${stats.overdue_tasks}/${stats.total_tasks}`,
          description: `Past due, ${period}`,
          icon: CalendarClock,
          tone: "brand",
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(stats.overdue_tasks_vs_last_week, false),
        },
        {
          id: "projects",
          label: "Active projects",
          value: `${stats.active_projects}/${stats.total_projects}`,
          description: filter.mode === "all" ? "Created so far" : `Created in ${period}`,
          icon: Layers,
          href: WORKSPACE_PROJECTS_MANAGEMENT_PATH,
          ...getTrend(stats.projects_vs_last_week, true),
        },
        {
          id: "completed",
          label: "Completed tasks",
          value: `${stats.completed_tasks}/${stats.total_tasks}`,
          description: `Finished, ${period}`,
          icon: CircleCheck,
          tone: "success",
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(stats.completed_tasks_vs_last_week, true),
        },
      ]}
    />
  );
}
