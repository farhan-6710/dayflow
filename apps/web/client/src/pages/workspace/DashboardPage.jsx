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
import { fetchDashboardStats, fetchTaskCompletion, fetchWeeklyInsights } from "@/services/dashboard/dashboardService";
import { getDateFilterDays } from "@/utils/shared/dateFilters";

// Workspace home: numbers, completion chart, todos and insights
export default function DashboardPage() {
  // The period the stat cards count
  const [filter, setFilter] = useState({ mode: "all" });

  // Fetch the numbers of the cards using the dashboard API
  const period = getDateFilterDays(filter);
  const stats = useQuery({
    queryKey: QUERY_KEYS.DASHBOARD_STATS(period),
    queryFn: () => fetchDashboardStats(period),
  });

  // Fetch the completed tasks per day using the dashboard API
  const taskCompletion = useQuery({
    queryKey: QUERY_KEYS.TASK_COMPLETION,
    queryFn: fetchTaskCompletion,
  });

  // Fetch this week's numbers using the dashboard API
  const weeklyInsights = useQuery({
    queryKey: QUERY_KEYS.WEEKLY_INSIGHTS,
    queryFn: fetchWeeklyInsights,
  });

  // Load everything again after an error
  const retry = () => {
    stats.refetch();
    taskCompletion.refetch();
    weeklyInsights.refetch();
  };

  // Render the dashboard page. Without data there is nothing to count, so only the error message shows
  return (
    <>
      <DashboardHero filter={filter} onFilterChange={setFilter} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        {(stats.isError || taskCompletion.isError || weeklyInsights.isError) && (
          <ErrorBanner message="Couldn't load your dashboard." onRetry={retry} />
        )}
        {!stats.isLoadingError && <DashboardStats isLoading={stats.isPending} stats={stats.data} filter={filter} />}
        <div className="grid min-w-0 grid-cols-1 gap-4 xl:grid-cols-[minmax(0,1fr)_24rem]">
          {!taskCompletion.isLoadingError && (
            <TaskCompletionChart isLoading={taskCompletion.isPending} days={taskCompletion.data ?? []} />
          )}
          <DashboardTodoList />
        </div>
        <div className="grid min-w-0 grid-cols-1 items-start gap-4 md:grid-cols-2 xl:grid-cols-3">
          {!weeklyInsights.isLoadingError && (
            <WeeklyInsightsCard isLoading={weeklyInsights.isPending} insights={weeklyInsights.data} />
          )}
          <ActivitySnapshotCard />
          <TimeTracker />
        </div>
      </div>
    </>
  );
}
