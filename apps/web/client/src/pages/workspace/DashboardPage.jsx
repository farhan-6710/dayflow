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
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchTasks } from "@/services/tasks/tasksService";

// Workspace home: numbers, completion chart, todos and insights
export default function DashboardPage() {
  // The period the stat cards count
  const [filter, setFilter] = useState({ mode: "all" });

  // Fetch the tasks using the tasks API
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS,
    queryFn: fetchTasks,
  });

  // Fetch the projects using the projects API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS,
    queryFn: fetchProjects,
  });

  // Load both again after an error
  const retry = () => {
    tasks.refetch();
    projects.refetch();
  };

  const isLoading = tasks.isPending || projects.isPending;
  // Without data there is nothing to count, so only the error message shows
  const hasFailed = tasks.isLoadingError || projects.isLoadingError;
  const taskList = tasks.data ?? [];

  // Render the dashboard page
  return (
    <>
      <DashboardHero filter={filter} onFilterChange={setFilter} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        {(tasks.isError || projects.isError) && (
          <ErrorBanner message="Couldn't load your dashboard." onRetry={retry} />
        )}
        {!hasFailed && (
          <DashboardStats isLoading={isLoading} tasks={taskList} projects={projects.data ?? []} filter={filter} />
        )}
        <div className="grid min-w-0 grid-cols-1 gap-4 xl:grid-cols-[minmax(0,1fr)_24rem]">
          {!hasFailed && <TaskCompletionChart isLoading={isLoading} tasks={taskList} />}
          <DashboardTodoList />
        </div>
        <div className="grid min-w-0 grid-cols-1 items-start gap-4 md:grid-cols-2 xl:grid-cols-3">
          {!hasFailed && <WeeklyInsightsCard isLoading={isLoading} tasks={taskList} />}
          <ActivitySnapshotCard />
          <TimeTracker />
        </div>
      </div>
    </>
  );
}
