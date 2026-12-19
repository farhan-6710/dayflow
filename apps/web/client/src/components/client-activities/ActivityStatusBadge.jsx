import { STATUS_LABELS } from "@/constants/client-activities/activityOptions";
import { cn } from "@/lib/utils";

const DOT_CLASS = {
  pending: "bg-muted-foreground/60",
  in_progress: "bg-chart-1",
  completed: "bg-primary",
};

// Pending, In progress or Completed, with a coloured dot
export default function ActivityStatusBadge({ status }) {
  return (
    <span className="inline-flex h-6 w-fit items-center gap-1.5 rounded-full border border-border bg-card px-2.5 text-xs">
      <span aria-hidden="true" className={cn("size-1.5 rounded-full", DOT_CLASS[status])} />
      {STATUS_LABELS[status]}
    </span>
  );
}
