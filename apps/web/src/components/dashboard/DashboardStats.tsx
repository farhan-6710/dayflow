import { CalendarClock, CircleCheck, Hourglass, Layers } from "lucide-react";

import StatsCards from "@/components/shared/StatsCards";
import { WORKSPACE_PROJECTS_MANAGEMENT_PATH, WORKSPACE_TASKS_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import type { Project } from "@/types/projects/project";
import type { DateFilter } from "@/types/shared/dateFilters";
import type { Task } from "@/types/tasks/task";
import { getWeekChange } from "@/utils/dashboard/weekChange";
import { formatDateFilterLabel, isInDateFilter } from "@/utils/shared/dateFiltersUtils";
import { serializeDateValue } from "@/utils/shared/dateValue";

type DashboardStatsProps = {
  isLoading: boolean;
  tasks: Task[];
  projects: Project[];
  filter: DateFilter;
};

const isOpen = (task: Task) => task.status === "todo" || task.status === "in_progress";

const isOverdue = (task: Task) =>
  isOpen(task) && task.due_date !== null && task.due_date < serializeDateValue(new Date());

// The "+2 vs last week" part of a card. Going up is good for some cards and bad for others
const getTrend = (change: number, upIsGood: boolean) => ({
  delta: change > 0 ? `+${change}` : `${change}`,
  deltaLabel: "vs last week",
  trend: change === 0 || change > 0 === upIsGood ? ("positive" as const) : ("negative" as const),
});

// A period reads as words ("this month"), a custom range keeps its capitalised dates
const getPeriodText = (filter: DateFilter) => {
  if (filter.mode === "all") return "all time";
  const label = formatDateFilterLabel(filter);
  return filter.mode === "period" ? label.toLowerCase() : label;
};

export default function DashboardStats({ isLoading, tasks, projects, filter }: DashboardStatsProps) {
  // The numbers only count what was created in the chosen period
  const periodTasks = tasks.filter((task) => isInDateFilter(task.created_at, filter));
  const periodProjects = projects.filter((project) => isInDateFilter(project.created_at, filter));
  const period = getPeriodText(filter);

  // The trends always compare the last two weeks, whatever the period
  const pendingChange = getWeekChange(tasks.filter(isOpen).map((task) => new Date(task.created_at)));
  const overdueChange = getWeekChange(tasks.filter(isOverdue).map((task) => new Date(`${task.due_date}T00:00`)));
  const projectsChange = getWeekChange(projects.map((project) => new Date(project.created_at)));
  const completedChange = getWeekChange(
    tasks.filter((task) => task.status === "done").map((task) => new Date(task.updated_at)),
  );

  return (
    <StatsCards
      isLoading={isLoading}
      cards={[
        {
          id: "pending",
          label: "Pending tasks",
          value: `${periodTasks.filter(isOpen).length}/${periodTasks.length}`,
          description: `Still to do, ${period}`,
          icon: Hourglass,
          href: WORKSPACE_TASKS_CALENDAR_PATH,
          ...getTrend(pendingChange, false),
        },
        {
          id: "overdue",
          label: "Overdue tasks",
          value: `${periodTasks.filter(isOverdue).length}/${periodTasks.length}`,
          description: `Past due, ${period}`,
          icon: CalendarClock,
          href: WORKSPACE_TASKS_CALENDAR_PATH,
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
          href: WORKSPACE_TASKS_CALENDAR_PATH,
          ...getTrend(completedChange, true),
        },
      ]}
    />
  );
}
