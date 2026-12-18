import { TASK_STATUS_DOT_CLASS, TASK_STATUS_LABELS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";
import type { TaskStatus } from "@/types/tasks/task";

const STATUSES = Object.keys(TASK_STATUS_LABELS) as TaskStatus[];

/** What each status dot colour on the calendar means. */
export default function TaskStatusLegend() {
  return (
    <ul className="mt-2 flex shrink-0 flex-wrap justify-center gap-x-3 gap-y-1 text-xs text-muted-foreground">
      {STATUSES.map((status) => (
        <li key={status} className="flex items-center gap-1.5">
          <span aria-hidden="true" className={cn("size-2 rounded-full", TASK_STATUS_DOT_CLASS[status])} />
          {TASK_STATUS_LABELS[status]}
        </li>
      ))}
    </ul>
  );
}
