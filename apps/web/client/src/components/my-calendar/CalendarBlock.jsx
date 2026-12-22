import TaskStatusBadge from "@/components/tasks/TaskStatusBadge";
import { CALENDAR_BLOCK_CLASS } from "@/constants/my-calendar/calendar";
import { TASK_STATUS_LABELS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";
import { formatTimeRange } from "@/utils/my-calendar/calendarTimeline";

// One task, client task or meeting on the week or day timeline
export default function CalendarBlock({ positioned, compact, onOpen }) {
  const { item, topPx, heightPx, leftPercent, widthPercent } = positioned;
  const range = formatTimeRange(item.time);

  return (
    <button
      type="button"
      aria-label={`${item.title}, ${range ?? "no time"}, ${TASK_STATUS_LABELS[item.status]}`}
      onClick={(event) => {
        event.stopPropagation();
        onOpen(item);
      }}
      style={{ top: topPx, height: heightPx, left: `calc(${leftPercent}% + 2px)`, width: `calc(${widthPercent}% - 4px)` }}
      className={cn(
        "absolute z-[1] overflow-hidden rounded-md border-l-4 text-left transition-opacity outline-none hover:opacity-90 focus-visible:ring-[3px] focus-visible:ring-ring/50",
        compact ? "px-1.5 py-1" : "flex items-start justify-between gap-3 px-3 py-2",
        CALENDAR_BLOCK_CLASS[item.status],
      )}
    >
      {compact ? (
        <>
          <span className="block truncate text-xs leading-tight">{item.title}</span>
          <span className="mt-0.5 block truncate text-[10px] leading-tight text-muted-foreground">{range}</span>
          <span className="block truncate text-[10px] leading-tight text-muted-foreground">{item.detail}</span>
        </>
      ) : (
        <>
          <span className="min-w-0 flex-1">
            <span className="block truncate text-sm leading-tight">{item.title}</span>
            <span className="mt-0.5 block truncate text-xs text-muted-foreground">{item.detail}</span>
            <span className="mt-0.5 block truncate text-xs text-muted-foreground">{range}</span>
          </span>
          <span className="hidden min-[420px]:inline-flex">
            <TaskStatusBadge status={item.status} />
          </span>
        </>
      )}
    </button>
  );
}
