import { useQuery } from "@tanstack/react-query";
import { ChartPie, CircleCheck, ListChecks, NotebookPen } from "lucide-react";

import NotesByProjectChart from "@/components/analytics/NotesByProjectChart";
import ProjectsChart from "@/components/analytics/ProjectsChart";
import TaskStatusChart from "@/components/analytics/TaskStatusChart";
import ChartSkeleton from "@/components/shared/ChartSkeleton";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import StatsCards from "@/components/shared/StatsCards";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchAnalyticsStats } from "@/services/dashboard/dashboardService";
import { fetchProjects } from "@/services/projects/projectsService";

// Charts about tasks, projects and notes
export default function AnalyticsPage() {
  // Fetch the numbers of the tasks and notes using the dashboard API
  const stats = useQuery({
    queryKey: QUERY_KEYS.ANALYTICS_STATS,
    queryFn: fetchAnalyticsStats,
  });

  // Fetch the projects using the projects API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS,
    queryFn: fetchProjects,
  });

  const isLoading = stats.isPending || projects.isPending;

  // Without data there is nothing to count, so only the error message shows
  const hasFailed = stats.isLoadingError || projects.isLoadingError;

  // Load everything again after an error
  const retry = () => {
    stats.refetch();
    projects.refetch();
  };

  const totalTasks = stats.data?.total_tasks ?? 0;
  const completedTasks = stats.data?.completed_tasks ?? 0;
  const totalNotes = stats.data?.total_notes ?? 0;
  const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

  // Render the analytics page
  return (
    <>
      <PageHeader heading="Analytics" description="How your tasks and projects are doing, and where your notes live." />
      <div className="grid min-w-0 gap-4">
        {(stats.isError || projects.isError) && (
          <ErrorBanner message="Couldn't load your analytics." onRetry={retry} />
        )}
        {!hasFailed && (
          <StatsCards
            isLoading={isLoading}
            cards={[
              { id: "total", label: "Total tasks", value: totalTasks, icon: ListChecks, description: "Personal tasks" },
              {
                id: "completed",
                label: "Completed",
                value: `${completedTasks}/${totalTasks}`,
                icon: CircleCheck,
                tone: "success",
                description: "Tasks marked done",
              },
              {
                id: "rate",
                label: "Completion rate",
                value: `${completionRate}%`,
                icon: ChartPie,
                description: "Share of tasks done",
              },
              {
                id: "notes",
                label: "Total notes",
                value: totalNotes,
                icon: NotebookPen,
                description: "Across all projects",
              },
            ]}
          />
        )}
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)]">
          {isLoading && (
            <>
              <div className="grid min-w-0 gap-4">
                <ChartSkeleton title="Tasks by status" chartClassName="h-72" />
                <ChartSkeleton title="Projects" chartClassName="h-48" />
              </div>
              <ChartSkeleton title="Notes per project" chartClassName="h-[32rem]" />
            </>
          )}
          {stats.data && projects.data && (
            <>
              <div className="grid min-w-0 gap-4">
                <TaskStatusChart tasksByStatus={stats.data.tasks_by_status} />
                <ProjectsChart projects={projects.data} />
              </div>
              <NotesByProjectChart notesPerProject={stats.data.notes_per_project} />
            </>
          )}
        </div>
      </div>
    </>
  );
}
