import { useQuery } from "@tanstack/react-query";
import { CalendarClock, FolderKanban, Hourglass } from "lucide-react";

import { StatArt } from "@/components/shared/Art";
import ErrorBanner from "@/components/shared/ErrorBanner";
import IconTile from "@/components/shared/IconTile";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchProjects } from "@/services/projects/projectsService";
import { fetchReminders } from "@/services/reminders/remindersService";
import { fetchTasks } from "@/services/tasks/tasksService";

// Open tasks, projects and reminders on the account page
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

  // Fetch the reminders using the reminders API
  const reminders = useQuery({
    queryKey: QUERY_KEYS.REMINDERS,
    queryFn: fetchReminders,
  });

  // Without data there is nothing to count, so only the error message shows
  const hasFailed = tasks.isLoadingError || projects.isLoadingError || reminders.isLoadingError;

  // Load everything again after an error
  const retry = () => {
    tasks.refetch();
    projects.refetch();
    reminders.refetch();
  };

  const pendingTasks = (tasks.data ?? []).filter((task) => task.status === "todo" || task.status === "in_progress");

  const items = [
    { label: "Pending tasks", value: pendingTasks.length, hint: "Still open", icon: Hourglass, art: "bars", tone: "brand" },
    { label: "Projects", value: projects.data?.length ?? 0, hint: "In your workspace", icon: FolderKanban, art: "line" },
    { label: "Reminders", value: reminders.data?.length ?? 0, hint: "Recurring nudges", icon: CalendarClock, art: "dots" },
  ];

  return (
    <div className="grid min-w-0 gap-3">
      {(tasks.isError || projects.isError || reminders.isError) && (
        <ErrorBanner message="Couldn't load account overview." onRetry={retry} />
      )}
      {!hasFailed && (
        <Phantom loading={tasks.isPending || projects.isPending || reminders.isPending}>
          <div className="grid min-w-0 gap-3 sm:grid-cols-3">
            {items.map(({ label, value, hint, icon, tone, art }) => (
              <Reveal key={label} className={cn(panelClassName, "p-4")}>
                <StatArt name={art} tone={tone} />
                <div className="flex items-start justify-between gap-2">
                  <p className="text-sm text-muted-foreground">{label}</p>
                  <IconTile icon={icon} tone={tone} className="size-9" />
                </div>
                <div className="mt-2 flex min-w-0 items-baseline gap-2">
                  <p className="min-w-10 shrink-0 text-2xl tabular-nums">{value}</p>
                  <p className="min-w-0 text-xs leading-snug text-muted-foreground">{hint}</p>
                </div>
              </Reveal>
            ))}
          </div>
        </Phantom>
      )}
    </div>
  );
}
