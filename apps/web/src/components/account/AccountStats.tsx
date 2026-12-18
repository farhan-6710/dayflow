import { useQuery } from "@tanstack/react-query";
import { CalendarClock, FolderKanban, Hourglass } from "lucide-react";

import ErrorBanner from "@/components/shared/ErrorBanner";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchReminders } from "@/services/reminders/remindersService";
import { fetchTasks } from "@/services/tasks/tasksService";

export default function AccountStats() {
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

  // Get the reminders
  const reminders = useQuery({
    queryKey: QUERY_KEYS.REMINDERS_OF_USER(userId),
    queryFn: () => fetchReminders(userId),
  });

  // Load everything again after an error
  const retry = () => {
    void tasks.refetch();
    void projects.refetch();
    void reminders.refetch();
  };

  const pendingTasks = (tasks.data ?? []).filter((task) => task.status === "todo" || task.status === "in_progress");

  const items = [
    { label: "Pending tasks", value: pendingTasks.length, hint: "Still open", icon: Hourglass },
    { label: "Projects", value: projects.data?.length ?? 0, hint: "In your workspace", icon: FolderKanban },
    { label: "Reminders", value: reminders.data?.length ?? 0, hint: "Recurring nudges", icon: CalendarClock },
  ];

  return (
    <div className="grid min-w-0 gap-3">
      {(tasks.isError || projects.isError || reminders.isError) && (
        <ErrorBanner message="Couldn't load account overview." onRetry={retry} />
      )}
      <Phantom loading={tasks.isPending || projects.isPending || reminders.isPending}>
        <div className="grid min-w-0 gap-3 sm:grid-cols-3">
          {items.map(({ label, value, hint, icon: Icon }) => (
            <Reveal key={label} className={cn(panelClassName, "p-4")}>
              <div className="flex items-start justify-between gap-2">
                <p className="text-sm text-muted-foreground">{label}</p>
                <span
                  data-shimmer-no-children
                  className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-muted/60"
                >
                  <Icon className="size-4" aria-hidden="true" />
                </span>
              </div>
              <div className="mt-2 flex min-w-0 items-baseline gap-2">
                <p className="min-w-10 shrink-0 text-2xl tabular-nums">{value}</p>
                <p className="min-w-0 text-xs leading-snug text-muted-foreground">{hint}</p>
              </div>
            </Reveal>
          ))}
        </div>
      </Phantom>
    </div>
  );
}
