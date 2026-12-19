import { TASK_STATUS_CHIP_CLASS, TASK_STATUS_DOT_CLASS, TASK_STATUS_LABELS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";

// The status of a task in its colour
export default function TaskStatusBadge({ status }) {
  return (
    <span className={cn("inline-flex h-6 w-fit shrink-0 items-center gap-1.5 rounded-full px-2.5 text-xs", TASK_STATUS_CHIP_CLASS[status])}>
      <span aria-hidden="true" className={cn("size-1.5 rounded-full", TASK_STATUS_DOT_CLASS[status])} />
      {TASK_STATUS_LABELS[status]}
    </span>
  );
}
