import { CALENDAR_BLOCK_CLASS } from "@/constants/my-calendar/calendar";
import { cn } from "@/lib/utils";

/** A task or activity with no time, above the timeline. */
export default function UntimedChip({ item, onOpen }) {
  return (
    <button
      type="button"
      onClick={() => onOpen(item)}
      className={cn(
        "w-full truncate rounded border-l-4 px-1.5 py-0.5 text-left text-xs outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50",
        CALENDAR_BLOCK_CLASS[item.status],
      )}
    >
      {item.title}
    </button>
  );
}
