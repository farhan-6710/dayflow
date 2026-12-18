import { useState } from "react";
import { useQuery } from "@tanstack/react-query";

import ActivitySnapshotCard from "@/components/dashboard/ActivitySnapshotCard";
import DashboardHero from "@/components/dashboard/DashboardHero";
import DashboardStats from "@/components/dashboard/DashboardStats";
import DashboardTodoList from "@/components/dashboard/DashboardTodoList";
import TaskCompletionChart from "@/components/dashboard/TaskCompletionChart";
import TimeTracker from "@/components/dashboard/TimeTracker";
import WeeklyInsightsCard from "@/components/dashboard/WeeklyInsightsCard";
import ErrorBanner from "@/components/shared/ErrorBanner";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchTasks } from "@/services/tasks/tasksService";
import type { DateFilter } from "@/types/shared/dateFilters";

export default function DashboardPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The period the stat cards count
  const [filter, setFilter] = useState<DateFilter>({ mode: "all" });

  // Get the tasks
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS_OF_USER(userId),
    queryFn: () => fetchTasks(userId),
  });

  // Get the projects
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_USER(userId),
    queryFn: () => fetchProjects(userId),
  });

  // Load both again after an error
  const retry = () => {
    void tasks.refetch();
    void projects.refetch();
  };

  const isLoading = tasks.isPending || projects.isPending;
  const taskList = tasks.data ?? [];

  // Render the dashboard page
  return (
    <>
      <DashboardHero filter={filter} onFilterChange={setFilter} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        {(tasks.isError || projects.isError) && (
          <ErrorBanner message="Couldn't load your dashboard." onRetry={retry} />
        )}
        <DashboardStats isLoading={isLoading} tasks={taskList} projects={projects.data ?? []} filter={filter} />
        <div className="grid min-w-0 grid-cols-1 gap-4 xl:grid-cols-[minmax(0,1fr)_24rem]">
          <TaskCompletionChart isLoading={isLoading} tasks={taskList} />
          <DashboardTodoList />
        </div>
        <div className="grid min-w-0 grid-cols-1 items-start gap-4 md:grid-cols-2 xl:grid-cols-3">
          <WeeklyInsightsCard isLoading={isLoading} tasks={taskList} />
          <ActivitySnapshotCard />
          <TimeTracker />
        </div>
      </div>
    </>
  );
}
