import { useEffect, useRef } from "react";
import { format, isSameDay, isToday } from "date-fns";

import TimelineColumn from "@/components/my-calendar/TimelineColumn";
import TimelineHourLabels from "@/components/my-calendar/TimelineHourLabels";
import TimelineHourLines from "@/components/my-calendar/TimelineHourLines";
import NoTimeItem from "@/components/my-calendar/NoTimeItem";
import {
  TIMELINE_EDGE_PAD_PX,
  TIMELINE_HEIGHT_PX,
  TIMELINE_HOUR_HEIGHT_PX,
  TIMELINE_SCROLL_HOUR,
  TIMELINE_START_HOUR,
} from "@/constants/my-calendar/calendar";
import { cn } from "@/lib/utils";
import { serializeDateValue } from "@/utils/shared/dateValue";
import { buildWeekDays } from "@/utils/my-calendar/calendarGrid";
import { itemsWithoutTime } from "@/utils/my-calendar/calendarTimeline";

const COLUMNS = "grid-cols-[3.5rem_repeat(7,minmax(0,1fr))] sm:grid-cols-[4rem_repeat(7,minmax(0,1fr))]";

// A day above its column: a click selects it
function WeekDayButton({ day, selected, onSelect }) {
  return (
    <button
      type="button"
      aria-pressed={selected}
      aria-label={format(day, "EEEE, MMMM d")}
      onClick={() => onSelect(day)}
      className="flex flex-col items-center gap-1 rounded-lg pb-2 outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
    >
      <span className="text-[10px] text-muted-foreground sm:text-xs">{format(day, "EEE")}</span>
      <span
        className={cn(
          "inline-flex size-7 items-center justify-center rounded-full text-sm tabular-nums sm:size-8",
          selected && "bg-brand-face text-brand-foreground",
          isToday(day) && !selected && "ring-1 ring-brand",
        )}
      >
        {format(day, "d")}
      </span>
    </button>
  );
}

// The items without a time, above the hours
function NoTimeRow({ days, itemsFor, onOpenItem }) {
  return (
    <div className={cn("grid border-t border-border py-1", COLUMNS)}>
      <div className="sticky left-0 bg-card pr-2 text-right text-[10px] text-muted-foreground sm:text-xs">No time</div>
      {days.map((day) => (
        <div key={day.toISOString()} className="grid min-w-0 content-start gap-0.5 px-0.5">
          {itemsWithoutTime(itemsFor(day)).map((item) => (
            <NoTimeItem key={item.key} item={item} onOpen={onOpenItem} />
          ))}
        </div>
      ))}
    </div>
  );
}

/** The day headers sit inside the scroller, so they stay lined up with their columns when a phone scrolls sideways. */
export default function CalendarWeekView({ cursor, selectedDate, itemsByDate, onSelectDate, onAddAt, onOpenItem }) {
  const scrollerRef = useRef(null);
  const days = buildWeekDays(cursor);
  const itemsFor = (day) => itemsByDate.get(serializeDateValue(day)) ?? [];
  const hasItemsWithoutTime = days.some((day) => itemsWithoutTime(itemsFor(day)).length > 0);

  // Start at the working hours instead of midnight
  useEffect(() => {
    scrollerRef.current?.scrollTo({ top: (TIMELINE_SCROLL_HOUR - TIMELINE_START_HOUR) * TIMELINE_HOUR_HEIGHT_PX });
  }, []);

  return (
    <div ref={scrollerRef} className="mt-4 min-h-0 flex-1 overflow-auto">
      <div className="min-w-[32rem] sm:min-w-[36rem]">
        <div className="sticky top-0 z-[4] bg-card">
          <div className={cn("grid", COLUMNS)}>
            <div className="sticky left-0 bg-card" />
            {days.map((day) => (
              <WeekDayButton key={day.toISOString()} day={day} selected={isSameDay(day, selectedDate)} onSelect={onSelectDate} />
            ))}
          </div>
          {hasItemsWithoutTime && (
            <NoTimeRow days={days} itemsFor={itemsFor} onOpenItem={onOpenItem} />
          )}
        </div>
        <div className="flex" style={{ height: TIMELINE_HEIGHT_PX + TIMELINE_EDGE_PAD_PX * 2 }}>
          <TimelineHourLabels />
          <div
            className="relative grid flex-1 grid-cols-7"
            style={{ marginTop: TIMELINE_EDGE_PAD_PX, marginBottom: TIMELINE_EDGE_PAD_PX, height: TIMELINE_HEIGHT_PX }}
          >
            <TimelineHourLines />
            {days.map((day) => (
              <div
                key={day.toISOString()}
                className={cn("relative min-h-0 border-l border-border first:border-l-0", isSameDay(day, selectedDate) && "bg-accent/50")}
              >
                <TimelineColumn date={day} items={itemsFor(day)} compact onAddAt={onAddAt} onOpenItem={onOpenItem} />
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
