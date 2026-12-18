import { format } from "date-fns";

import TaskBlock from "@/components/tasks/TaskBlock";
import { formatTimeLabel } from "@/constants/shared/times";
import { TIMELINE_END_HOUR, TIMELINE_HOUR_HEIGHT_PX, TIMELINE_START_HOUR } from "@/constants/tasks/calendar";
import type { Task } from "@/types/tasks/task";
import { positionTasks } from "@/utils/tasks/taskTimeline";

type TaskOpenHandler = { onOpenTask: (task: Task) => void };

type TimelineHandlers = TaskOpenHandler & { onAddAt: (date: Date, time: string) => void };

type TimelineColumnProps = TimelineHandlers & {
  date: Date;
  tasks: Task[];
  compact?: boolean;
};

const SLOT_HOURS = Array.from({ length: TIMELINE_END_HOUR - TIMELINE_START_HOUR }, (_, index) => TIMELINE_START_HOUR + index);

/** One day: an add-a-task button per hour, with the day's task blocks on top. */
export default function TimelineColumn({ date, tasks, compact, onAddAt, onOpenTask }: TimelineColumnProps) {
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
      {positionTasks(tasks).map((positioned) => (
        <TaskBlock key={positioned.task.id} positioned={positioned} compact={compact} onOpen={onOpenTask} />
      ))}
    </>
  );
}
