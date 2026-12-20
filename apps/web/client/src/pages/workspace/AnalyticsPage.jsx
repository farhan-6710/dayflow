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
import { fetchNotes } from "@/services/notes/notesService";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchTasks } from "@/services/tasks/tasksService";

// Charts about tasks, projects and notes
export default function AnalyticsPage() {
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

  // Fetch the notes using the notes API
  const notes = useQuery({
    queryKey: QUERY_KEYS.NOTES,
    queryFn: fetchNotes,
  });

  const isLoading = tasks.isPending || projects.isPending || notes.isPending;

  // Without data there is nothing to count, so only the error message shows
  const hasFailed = tasks.isLoadingError || projects.isLoadingError || notes.isLoadingError;

  // Load everything again after an error
  const retry = () => {
    tasks.refetch();
    projects.refetch();
    notes.refetch();
  };

  const totalTasks = tasks.data?.length ?? 0;
  const completedTasks = (tasks.data ?? []).filter((task) => task.status === "done").length;
  const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

  // Render the analytics page
  return (
    <>
      <PageHeader heading="Analytics" description="How your tasks and projects are doing, and where your notes live." />
      <div className="grid min-w-0 gap-4">
        {(tasks.isError || projects.isError || notes.isError) && (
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
                value: notes.data?.length ?? 0,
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
          {tasks.data && projects.data && notes.data && (
            <>
              <div className="grid min-w-0 gap-4">
                <TaskStatusChart tasks={tasks.data} />
                <ProjectsChart projects={projects.data} />
              </div>
              <NotesByProjectChart projects={projects.data} notes={notes.data} />
            </>
          )}
        </div>
      </div>
    </>
  );
}
