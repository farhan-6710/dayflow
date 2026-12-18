import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TaskStatusLegend from "@/components/tasks/TaskStatusLegend";
import TasksCalendarToolbar from "@/components/tasks/TasksCalendarToolbar";
import TasksDayView from "@/components/tasks/TasksDayView";
import TasksMonthView from "@/components/tasks/TasksMonthView";
import TasksWeekView from "@/components/tasks/TasksWeekView";
import { panelClassName } from "@/constants/shared/layoutStyles";
import type { useCalendarNavigation } from "@/hooks/tasks/useCalendarNavigation";
import { cn } from "@/lib/utils";
import type { Task } from "@/types/tasks/task";
import { serializeDateValue } from "@/utils/shared/dateValue";

type TasksCalendarProps = {
  isLoading: boolean;
  calendar: ReturnType<typeof useCalendarNavigation>;
  tasksByDate: Map<string, Task[]>;
  onAddAt: (date: Date, time: string) => void;
  onOpenTask: (task: Task) => void;
};

// The big panel: toolbar, then the month, week or day view
export default function TasksCalendar({ isLoading, calendar, tasksByDate, onAddAt, onOpenTask }: TasksCalendarProps) {
  return (
    <Phantom loading={isLoading} className="min-h-0">
      <Reveal
        as="section"
        className={cn(
          panelClassName,
          "flex h-[min(40rem,82dvh)] min-w-0 flex-col overflow-hidden p-3 sm:p-5 xl:h-full xl:min-h-0",
        )}
      >
        <TasksCalendarToolbar
          title={calendar.title}
          view={calendar.view}
          onViewChange={calendar.setView}
          onPrevious={calendar.goPrevious}
          onNext={calendar.goNext}
          onToday={calendar.goToday}
        />
        {calendar.view === "month" && (
          <TasksMonthView
            month={calendar.cursorDate}
            selectedDate={calendar.selectedDate}
            tasksByDate={tasksByDate}
            onSelectDate={calendar.selectDate}
          />
        )}
        {calendar.view === "week" && (
          <TasksWeekView
            cursor={calendar.cursorDate}
            selectedDate={calendar.selectedDate}
            tasksByDate={tasksByDate}
            onSelectDate={calendar.selectDate}
            onAddAt={onAddAt}
            onOpenTask={onOpenTask}
          />
        )}
        {calendar.view === "day" && (
          <TasksDayView
            date={calendar.selectedDate}
            tasks={tasksByDate.get(serializeDateValue(calendar.selectedDate)) ?? []}
            onAddAt={onAddAt}
            onOpenTask={onOpenTask}
          />
        )}
        <TaskStatusLegend />
      </Reveal>
    </Phantom>
  );
}
