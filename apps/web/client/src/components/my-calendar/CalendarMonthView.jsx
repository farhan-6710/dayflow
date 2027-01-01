import { format, isSameDay, isSameMonth, isToday } from "date-fns";

import { TASK_STATUS_DOT_CLASS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";
import { serializeDateValue } from "@/utils/shared/dateValue";
import { buildMonthDays, WEEKDAY_SHORT } from "@/utils/my-calendar/calendarGrid";

const MAX_DOTS = 4;

// One day of the month, with a dot for each of its first items. A click selects it
function MonthDayButton({ day, items, selected, inMonth, onSelect }) {
  const today = isToday(day);
  return (
    <button
      type="button"
      aria-pressed={selected}
      aria-current={today ? "date" : undefined}
      aria-label={`${format(day, "EEEE, MMMM d")}, ${items.length === 1 ? "1 item" : `${items.length} items`}`}
      onClick={() => onSelect(day)}
      className={cn(
        "flex min-h-0 flex-col items-center gap-1 rounded-xl p-1 transition-colors outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 sm:gap-1.5 sm:p-1.5",
        selected ? "bg-accent" : "hover:bg-accent/60",
      )}
    >
      <span
        className={cn(
          "inline-flex size-6 shrink-0 items-center justify-center rounded-full text-xs tabular-nums sm:size-8 sm:text-sm",
          !inMonth && "text-muted-foreground",
          selected && "bg-brand-face text-brand-foreground",
          today && !selected && "text-brand-text ring-1 ring-brand",
        )}
      >
        {format(day, "d")}
      </span>
      {items.length > 0 && (
        <span className="flex items-center justify-center gap-0.5 sm:gap-1" aria-hidden="true">
          {items.slice(0, MAX_DOTS).map((item) => (
            <span key={item.key} className={cn("size-1.5 shrink-0 rounded-full", TASK_STATUS_DOT_CLASS[item.status])} />
          ))}
        </span>
      )}
    </button>
  );
}

// The calendar for a month
export default function CalendarMonthView({ month, selectedDate, itemsByDate, onSelectDate }) {
  return (
    <div className="mt-4 flex min-h-0 flex-1 flex-col overflow-hidden" role="group" aria-label={format(month, "MMMM yyyy")}>
      <div className="grid shrink-0 grid-cols-7 gap-1 border-b border-border pb-2">
        {WEEKDAY_SHORT.map((label) => (
          <div key={label} aria-hidden="true" className="text-center text-xs text-muted-foreground">
            {label}
          </div>
        ))}
      </div>
      <div className="mt-1 grid min-h-0 flex-1 grid-cols-7 grid-rows-6 gap-1">
        {buildMonthDays(month).map((day) => (
          <MonthDayButton
            key={day.toISOString()}
            day={day}
            items={itemsByDate.get(serializeDateValue(day)) ?? []}
            selected={isSameDay(day, selectedDate)}
            inMonth={isSameMonth(day, month)}
            onSelect={onSelectDate}
          />
        ))}
      </div>
    </div>
  );
}
