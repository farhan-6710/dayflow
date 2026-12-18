import { useQuery } from "@tanstack/react-query";
import { ChartPie, CircleCheck, ListChecks, NotebookPen } from "lucide-react";

import NotesByProjectChart from "@/components/analytics/NotesByProjectChart";
import TaskStatusChart from "@/components/analytics/TaskStatusChart";
import ChartSkeleton from "@/components/shared/ChartSkeleton";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import StatsCards from "@/components/shared/StatsCards";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchNotes } from "@/services/notes/notesService";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchTasks } from "@/services/tasks/tasksService";

export default function AnalyticsPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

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

  // Get the notes
  const notes = useQuery({
    queryKey: QUERY_KEYS.NOTES_OF_USER(userId),
    queryFn: () => fetchNotes(userId),
  });

  const isLoading = tasks.isPending || projects.isPending || notes.isPending;

  // Load everything again after an error
  const retry = () => {
    void tasks.refetch();
    void projects.refetch();
    void notes.refetch();
  };

  const totalTasks = tasks.data?.length ?? 0;
  const completedTasks = (tasks.data ?? []).filter((task) => task.status === "done").length;
  const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

  // Render the analytics page
  return (
    <>
      <PageHeader heading="Analytics" description="How your tasks are moving, and where your notes live." />
      <div className="grid min-w-0 gap-4">
        {(tasks.isError || projects.isError || notes.isError) && (
          <ErrorBanner message="Couldn't load your analytics." onRetry={retry} />
        )}
        <StatsCards
          isLoading={isLoading}
          cards={[
            { id: "total", label: "Total tasks", value: totalTasks, icon: ListChecks, description: "Personal tasks" },
            {
              id: "completed",
              label: "Completed",
              value: `${completedTasks}/${totalTasks}`,
              icon: CircleCheck,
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
        <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)]">
          {isLoading && (
            <>
              <ChartSkeleton title="Tasks by status" chartClassName="h-72" />
              <ChartSkeleton title="Notes per project" chartClassName="h-[32rem]" />
            </>
          )}
          {tasks.data && projects.data && notes.data && (
            <>
              <TaskStatusChart tasks={tasks.data} />
              <NotesByProjectChart projects={projects.data} notes={notes.data} />
            </>
          )}
        </div>
      </div>
    </>
  );
}
