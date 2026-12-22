import { format } from "date-fns";

import CalendarBlock from "@/components/my-calendar/CalendarBlock";
import { formatTimeLabel } from "@/constants/shared/times";
import { TIMELINE_END_HOUR, TIMELINE_HOUR_HEIGHT_PX, TIMELINE_START_HOUR } from "@/constants/my-calendar/calendar";
import { positionItems } from "@/utils/my-calendar/calendarTimeline";

const SLOT_HOURS = Array.from({ length: TIMELINE_END_HOUR - TIMELINE_START_HOUR }, (_, index) => TIMELINE_START_HOUR + index);

/** One day: an add-a-task button per hour, with the day's tasks and activities on top. */
export default function TimelineColumn({ date, items, compact, onAddAt, onOpenItem }) {
  return (
    <>
      {SLOT_HOURS.map((hour, index) => {
        const time = formatTimeLabel(hour, 0);
        return (
          <button
            key={hour}
            type="button"
            aria-label={`Add task on ${format(date, "MMMM d")} at ${time}`}
            onClick={(event) => {
              event.stopPropagation();
              onAddAt(date, time);
            }}
            className="absolute inset-x-0 transition-colors outline-none hover:bg-muted/40 focus-visible:bg-muted/60"
            style={{ top: index * TIMELINE_HOUR_HEIGHT_PX, height: TIMELINE_HOUR_HEIGHT_PX }}
          />
        );
      })}
      {positionItems(items).map((positioned) => (
        <CalendarBlock key={positioned.item.key} positioned={positioned} compact={compact} onOpen={onOpenItem} />
      ))}
    </>
  );
}
