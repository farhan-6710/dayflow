import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { format } from "date-fns";
import { CalendarClock, Plus } from "lucide-react";
import { Link } from "react-router";

import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PanelHeading from "@/components/shared/PanelHeading";
import FadeIn from "@/components/shared/FadeIn";
import TableSkeleton from "@/components/shared/TableSkeleton";
import TaskFormDialog from "@/components/tasks/TaskFormDialog";
import TaskStatusBadge from "@/components/tasks/TaskStatusBadge";
import { Button } from "@/components/ui/button";
import { WORKSPACE_MY_CALENDAR_PATH } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import { parseDateValue } from "@/utils/shared/dateValue";

// The tasks of a client or a project. It shows its own loading and error.
// match: which tasks of the query to show. defaultProjectId: the project of a new task; without it (the portal)
// the list is read-only
export default function TasksSection({ queryKey, queryFn, match, defaultProjectId }) {
  const [creating, setCreating] = useState(false);
  const canEdit = defaultProjectId !== undefined;

  // Fetch the tasks, then keep the matching ones
  const tasks = useQuery({ queryKey, queryFn });
  const shown = (tasks.data ?? []).filter(match);

  // The due day and time of a task, such as "18 Dec 2026 · 10:00 AM"
  const dueLabel = (task) => {
    const date = parseDateValue(task.due_date);
    if (!date) return "No date";
    return [format(date, "d MMM yyyy"), task.due_time].filter(Boolean).join(" · ");
  };

  // One row's text. In the workspace it opens the task's day in My Calendar
  const rowContent = (task) => (
    <>
      <span className="grid min-w-0 flex-1">
        <span className={cn("truncate", task.status === "done" && "text-muted-foreground line-through")}>{task.title}</span>
        <span className="truncate text-xs text-muted-foreground">{dueLabel(task)}</span>
      </span>
      <TaskStatusBadge status={task.status} />
    </>
  );
  const rowClass = "-mx-2 flex items-center gap-3 rounded-lg px-2 py-2.5";

  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading
        icon={CalendarClock}
        title="Tasks"
        action={
          canEdit && (
            <Button variant="brand" className="h-10" onClick={() => setCreating(true)}>
              <Plus aria-hidden="true" />
              New Task
            </Button>
          )
        }
      />
      {tasks.isError && <ErrorBanner message="Couldn't load the tasks." onRetry={() => tasks.refetch()} />}
      {tasks.isPending && <TableSkeleton rows={3} flush cells={["A task title goes here", "Status"]} />}
      {tasks.isSuccess && shown.length === 0 && (
        <EmptyState
          bare
          className="py-6"
          image="icon-empty-tasks"
          title="No tasks yet"
          description={canEdit ? "Add a task here, or choose this project in a task's form." : "Tasks your freelancer plans appear here."}
        />
      )}
      {shown.length > 0 && (
        <ul className="mt-2">
          {shown.map((task) => (
            <li key={task.id} className="border-b border-border last:border-b-0">
              {canEdit ? (
                <Link
                  to={task.due_date ? `${WORKSPACE_MY_CALENDAR_PATH}?date=${task.due_date}` : WORKSPACE_MY_CALENDAR_PATH}
                  className={cn(rowClass, "outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50")}
                >
                  {rowContent(task)}
                </Link>
              ) : (
                <div className={rowClass}>{rowContent(task)}</div>
              )}
            </li>
          ))}
        </ul>
      )}
      <AnimatePresence>
        {creating && (
          <TaskFormDialog key="dialog" task={null} defaultDate="" defaultProjectId={defaultProjectId} onClose={() => setCreating(false)} />
        )}
      </AnimatePresence>
    </FadeIn>
  );
}
