import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { format } from "date-fns";
import { CalendarClock, Plus } from "lucide-react";
import { Link } from "react-router";

import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PanelHeading from "@/components/shared/PanelHeading";
import Reveal from "@/components/shared/Reveal";
import TableSkeleton from "@/components/shared/TableSkeleton";
import TaskFormDialog from "@/components/tasks/TaskFormDialog";
import TaskStatusBadge from "@/components/tasks/TaskStatusBadge";
import { Button } from "@/components/ui/button";
import { WORKSPACE_TASKS_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchTasks } from "@/services/tasks/tasksService";
import { parseDateValue } from "@/utils/shared/dateValue";

// The tasks linked to the client, with a button to add one. It shows its own loading and error
export default function ClientTasksSection({ client }) {
  const [creating, setCreating] = useState(false);

  // Fetch the tasks using the tasks API, then keep the client's
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS,
    queryFn: fetchTasks,
  });
  const clientTasks = (tasks.data ?? []).filter((task) => task.client_id === client.id);

  // The due day and time of a task, such as "18 Dec 2026 · 10:00 AM"
  const dueLabel = (task) => {
    const date = parseDateValue(task.due_date);
    if (!date) return "No date";
    return [format(date, "d MMM yyyy"), task.due_time].filter(Boolean).join(" · ");
  };

  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading
        icon={CalendarClock}
        title="Tasks"
        action={
          <Button variant="brand" className="h-10" onClick={() => setCreating(true)}>
            <Plus aria-hidden="true" />
            New Task
          </Button>
        }
      />
      {tasks.isError && <ErrorBanner message="Couldn't load the tasks." onRetry={() => tasks.refetch()} />}
      {tasks.isPending && <TableSkeleton rows={3} flush cells={["A task title goes here", "Status"]} />}
      {tasks.isSuccess && clientTasks.length === 0 && (
        <EmptyState
          bare
          className="py-6"
          image="icon-empty-tasks"
          title="No tasks yet"
          description="Add a task for this client, or choose the client in a task's form."
        />
      )}
      {clientTasks.length > 0 && (
        <ul className="mt-2">
          {clientTasks.map((task) => (
            <li key={task.id} className="border-b border-border last:border-b-0">
              <Link
                to={WORKSPACE_TASKS_CALENDAR_PATH}
                className="-mx-2 flex items-center gap-3 rounded-lg px-2 py-2.5 outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50"
              >
                <span className="grid min-w-0 flex-1">
                  <span className={cn("truncate", task.status === "done" && "text-muted-foreground line-through")}>{task.title}</span>
                  <span className="truncate text-xs text-muted-foreground">{dueLabel(task)}</span>
                </span>
                <TaskStatusBadge status={task.status} />
              </Link>
            </li>
          ))}
        </ul>
      )}
      <AnimatePresence>
        {creating && <TaskFormDialog key="dialog" task={null} defaultDate="" defaultClientId={client.id} onClose={() => setCreating(false)} />}
      </AnimatePresence>
    </Reveal>
  );
}
