import { useQuery } from "@tanstack/react-query";
import { FolderKanban, Hourglass } from "lucide-react";

import ErrorBanner from "@/components/shared/ErrorBanner";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import StatCard from "@/components/shared/StatCard";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchTasks } from "@/services/tasks/tasksService";

// Open tasks and projects on the account page
export default function AccountStats() {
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

  // Without data there is nothing to count, so only the error message shows
  const hasFailed = tasks.isLoadingError || projects.isLoadingError;

  // Load everything again after an error
  const retry = () => {
    tasks.refetch();
    projects.refetch();
  };

  const pendingTasks = (tasks.data ?? []).filter((task) => task.status === "todo" || task.status === "in_progress");

  const items = [
    { label: "Pending tasks", value: pendingTasks.length, description: "Still open", icon: Hourglass, tone: "brand" },
    { label: "Projects", value: projects.data?.length ?? 0, description: "In your workspace", icon: FolderKanban },
  ];

  return (
    <div className="grid min-w-0 gap-4">
      {(tasks.isError || projects.isError) && (
        <ErrorBanner message="Couldn't load account overview." onRetry={retry} />
      )}
      {!hasFailed && (
        <LoadingSkeleton loading={tasks.isPending || projects.isPending}>
          <div className="grid min-w-0 gap-4 sm:grid-cols-2">
            {items.map((item) => (
              <StatCard key={item.label} card={item} />
            ))}
          </div>
        </LoadingSkeleton>
      )}
    </div>
  );
}
