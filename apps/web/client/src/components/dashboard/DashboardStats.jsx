import { CalendarClock, CircleCheck, Hourglass, Layers } from "lucide-react";
import { differenceInCalendarDays } from "date-fns";

import StatsCards from "@/components/shared/StatsCards";
import { WORKSPACE_PROJECTS_MANAGEMENT_PATH, WORKSPACE_MY_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import { formatDateFilterLabel, isInDateFilter } from "@/utils/shared/dateFilters";
import { serializeDateValue } from "@/utils/shared/dateValue";
import { isTaskOpen, isTaskOverdue } from "@/utils/tasks/openTasks";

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

// How many dates fall in the last 7 days, minus how many fall in the 7 days before that
function getWeekChange(dates) {
  const daysAgo = dates.map((date) => differenceInCalendarDays(new Date(), date));
  const lastWeek = daysAgo.filter((days) => days >= 0 && days < 7).length;
  const weekBefore = daysAgo.filter((days) => days >= 7 && days < 14).length;
  return lastWeek - weekBefore;
}

// The number cards on the dashboard, for the chosen period
export default function DashboardStats({ isLoading, tasks, projects, filter }) {
  // The numbers only count what was created in the chosen period
  const periodTasks = tasks.filter((task) => isInDateFilter(task.created_at, filter));
  const periodProjects = projects.filter((project) => isInDateFilter(project.created_at, filter));
  const period = getPeriodText(filter);

  const today = serializeDateValue(new Date());
  const isOverdue = (task) => isTaskOverdue(task, today);

  // The trends always compare the last two weeks, whatever the period
  const pendingChange = getWeekChange(tasks.filter(isTaskOpen).map((task) => new Date(task.created_at)));
  const overdueChange = getWeekChange(tasks.filter(isOverdue).map((task) => new Date(`${task.due_date}T00:00`)));
  const projectsChange = getWeekChange(projects.map((project) => new Date(project.created_at)));
  const completedChange = getWeekChange(
    tasks.filter((task) => task.status === "done").map((task) => new Date(task.updated_at)),
  );

  return (
    <StatsCards
      isLoading={isLoading}
      tab={period}
      cards={[
        {
          id: "pending",
          label: "Pending tasks",
          value: `${periodTasks.filter(isTaskOpen).length}/${periodTasks.length}`,
          description: `Still to do, ${period}`,
          icon: Hourglass,
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(pendingChange, false),
        },
        {
          id: "overdue",
          label: "Overdue tasks",
          value: `${periodTasks.filter(isOverdue).length}/${periodTasks.length}`,
          description: `Past due, ${period}`,
          icon: CalendarClock,
          tone: "brand",
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(overdueChange, false),
        },
        {
          id: "projects",
          label: "Active projects",
          value: `${periodProjects.filter((project) => project.is_active).length}/${periodProjects.length}`,
          description: filter.mode === "all" ? "Created so far" : `Created in ${period}`,
          icon: Layers,
          href: WORKSPACE_PROJECTS_MANAGEMENT_PATH,
          ...getTrend(projectsChange, true),
        },
        {
          id: "completed",
          label: "Completed tasks",
          value: `${periodTasks.filter((task) => task.status === "done").length}/${periodTasks.length}`,
          description: `Finished, ${period}`,
          icon: CircleCheck,
          tone: "success",
          href: WORKSPACE_MY_CALENDAR_PATH,
          ...getTrend(completedChange, true),
        },
      ]}
    />
  );
}
