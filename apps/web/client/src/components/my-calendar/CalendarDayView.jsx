import { useEffect, useRef } from "react";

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
import { itemsWithoutTime } from "@/utils/my-calendar/calendarTimeline";

// The calendar for one day, hour by hour
export default function CalendarDayView({ date, items, onAddAt, onOpenItem }) {
  const scrollerRef = useRef(null);
  const noTimeItems = itemsWithoutTime(items);

  // Start at the working hours instead of midnight
  useEffect(() => {
    scrollerRef.current?.scrollTo({ top: (TIMELINE_SCROLL_HOUR - TIMELINE_START_HOUR) * TIMELINE_HOUR_HEIGHT_PX });
  }, []);

  return (
    <div className="mt-4 flex min-h-0 flex-1 flex-col overflow-hidden">
      {noTimeItems.length > 0 && (
        <div className="mb-2 flex shrink-0 gap-2 border-b border-border pb-2">
          <span className="w-12 shrink-0 pr-0 text-right text-[10px] text-muted-foreground sm:w-14 sm:text-xs">No time</span>
          <div className="grid min-w-0 flex-1 gap-1">
            {noTimeItems.map((item) => (
              <NoTimeItem key={item.key} item={item} onOpen={onOpenItem} />
            ))}
          </div>
        </div>
      )}
      <div ref={scrollerRef} className="min-h-0 flex-1 overflow-y-auto">
        <div className="flex" style={{ height: TIMELINE_HEIGHT_PX + TIMELINE_EDGE_PAD_PX * 2 }}>
          <TimelineHourLabels />
          <div
            className="relative min-w-0 flex-1"
            style={{ marginTop: TIMELINE_EDGE_PAD_PX, marginBottom: TIMELINE_EDGE_PAD_PX, height: TIMELINE_HEIGHT_PX }}
          >
            <TimelineHourLines />
            <TimelineColumn date={date} items={items} onAddAt={onAddAt} onOpenItem={onOpenItem} />
          </div>
        </div>
      </div>
    </div>
  );
}
