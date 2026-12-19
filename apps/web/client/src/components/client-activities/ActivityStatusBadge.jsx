import { STATUS_LABELS } from "@/constants/client-activities/activityOptions";
import { cn } from "@/lib/utils";

const DOT_CLASS = {
  pending: "bg-muted-foreground/60",
  in_progress: "bg-brand",
  completed: "bg-success-text",
};

const CHIP_CLASS = {
  pending: "bg-muted-foreground/15",
  in_progress: "bg-brand/15",
  completed: "bg-success/15",
};

// Pending, In progress or Completed, with a coloured dot
export default function ActivityStatusBadge({ status }) {
  return (
    <span className={cn("inline-flex h-6 w-fit items-center gap-1.5 rounded-full px-2.5 text-xs", CHIP_CLASS[status])}>
      <span aria-hidden="true" className={cn("size-1.5 rounded-full", DOT_CLASS[status])} />
      {STATUS_LABELS[status]}
    </span>
  );
}
