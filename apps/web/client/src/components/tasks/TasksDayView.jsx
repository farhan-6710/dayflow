import { useEffect, useRef } from "react";

import TimelineColumn from "@/components/tasks/TimelineColumn";
import TimelineGutter from "@/components/tasks/TimelineGutter";
import TimelineHourLines from "@/components/tasks/TimelineHourLines";
import UntimedTaskChip from "@/components/tasks/UntimedTaskChip";
import {
  TIMELINE_EDGE_PAD_PX,
  TIMELINE_HEIGHT_PX,
  TIMELINE_HOUR_HEIGHT_PX,
  TIMELINE_SCROLL_HOUR,
  TIMELINE_START_HOUR,
} from "@/constants/tasks/calendar";
import { untimedTasks } from "@/utils/tasks/taskTimeline";

// The calendar for one day, hour by hour
export default function TasksDayView({ date, tasks, onAddAt, onOpenTask }) {
  const scrollerRef = useRef(null);
  const untimed = untimedTasks(tasks);

  // Start at the working hours instead of midnight
  useEffect(() => {
    scrollerRef.current?.scrollTo({ top: (TIMELINE_SCROLL_HOUR - TIMELINE_START_HOUR) * TIMELINE_HOUR_HEIGHT_PX });
  }, []);

  return (
    <div className="mt-4 flex min-h-0 flex-1 flex-col overflow-hidden">
      {untimed.length > 0 && (
        <div className="mb-2 flex shrink-0 gap-2 border-b border-border pb-2">
          <span className="w-12 shrink-0 pr-0 text-right text-[10px] text-muted-foreground sm:w-14 sm:text-xs">No time</span>
          <div className="grid min-w-0 flex-1 gap-1">
            {untimed.map((task) => (
              <UntimedTaskChip key={task.id} task={task} onOpen={onOpenTask} />
            ))}
          </div>
        </div>
      )}
      <div ref={scrollerRef} className="min-h-0 flex-1 overflow-y-auto">
        <div className="flex" style={{ height: TIMELINE_HEIGHT_PX + TIMELINE_EDGE_PAD_PX * 2 }}>
          <TimelineGutter />
          <div
            className="relative min-w-0 flex-1"
            style={{ marginTop: TIMELINE_EDGE_PAD_PX, marginBottom: TIMELINE_EDGE_PAD_PX, height: TIMELINE_HEIGHT_PX }}
          >
            <TimelineHourLines />
            <TimelineColumn date={date} tasks={tasks} onAddAt={onAddAt} onOpenTask={onOpenTask} />
          </div>
        </div>
      </div>
    </div>
  );
}
