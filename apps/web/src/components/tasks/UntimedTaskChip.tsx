import { TASK_BLOCK_CLASS } from "@/constants/tasks/calendar";
import { cn } from "@/lib/utils";
import type { Task } from "@/types/tasks/task";

type UntimedTaskChipProps = {
  task: Task;
  onOpen: (task: Task) => void;
};

/** A task with no time on the timeline. */
export default function UntimedTaskChip({ task, onOpen }: UntimedTaskChipProps) {
  return (
    <button
      type="button"
      onClick={() => onOpen(task)}
      className={cn(
        "w-full truncate rounded border-l-4 px-1.5 py-0.5 text-left text-xs outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50",
        TASK_BLOCK_CLASS[task.status],
      )}
    >
      {task.title}
    </button>
  );
}
