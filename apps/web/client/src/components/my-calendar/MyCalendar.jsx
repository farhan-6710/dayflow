import { PanelWaves } from "@/components/shared/BackgroundArt";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import FadeIn from "@/components/shared/FadeIn";
import TabFadeIn from "@/components/shared/TabFadeIn";
import CalendarToolbar from "@/components/my-calendar/CalendarToolbar";
import CalendarDayView from "@/components/my-calendar/CalendarDayView";
import CalendarMonthView from "@/components/my-calendar/CalendarMonthView";
import CalendarWeekView from "@/components/my-calendar/CalendarWeekView";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { TASK_STATUS_DOT_CLASS, TASK_STATUS_LABELS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";
import { serializeDateValue } from "@/utils/shared/dateValue";

const STATUSES = Object.keys(TASK_STATUS_LABELS);

/** What each status dot colour on the calendar means. */
function CalendarStatusLegend() {
  return (
    <ul className="mt-2 flex shrink-0 flex-wrap justify-center gap-x-3 gap-y-1 text-xs text-muted-foreground">
      {STATUSES.map((status) => (
        <li key={status} className="flex items-center gap-1.5">
          <span aria-hidden="true" className={cn("size-2 rounded-full", TASK_STATUS_DOT_CLASS[status])} />
          {TASK_STATUS_LABELS[status]}
        </li>
      ))}
    </ul>
  );
}

// The big panel: toolbar, then the month, week or day view
// isLoadingMonth: another month is on its way, while the calendar already shows its empty days
export default function MyCalendar({ isLoading, isLoadingMonth, calendar, itemsByDate, onAddAt, onOpenItem }) {
  return (
    <LoadingSkeleton loading={isLoading} className="min-h-0">
      <FadeIn
        as="section"
        className={cn(
          panelClassName,
          "flex h-[min(40rem,82dvh)] min-w-0 flex-col overflow-hidden p-3 sm:p-5 xl:h-full xl:min-h-0",
        )}
      >
        <PanelWaves />
        <CalendarToolbar
          title={calendar.title}
          isLoadingMonth={isLoadingMonth}
          view={calendar.view}
          onViewChange={calendar.setView}
          onPrevious={calendar.goPrevious}
          onNext={calendar.goNext}
          onToday={calendar.goToday}
        />
        <TabFadeIn tab={calendar.view} className="flex min-h-0 flex-1 flex-col">
          {calendar.view === "month" && (
            <CalendarMonthView
              month={calendar.shownDate}
              selectedDate={calendar.selectedDate}
              itemsByDate={itemsByDate}
              onSelectDate={calendar.selectDate}
            />
          )}
          {calendar.view === "week" && (
            <CalendarWeekView
              cursor={calendar.shownDate}
              selectedDate={calendar.selectedDate}
              itemsByDate={itemsByDate}
              onSelectDate={calendar.selectDate}
              onAddAt={onAddAt}
              onOpenItem={onOpenItem}
            />
          )}
          {calendar.view === "day" && (
            <CalendarDayView
              date={calendar.selectedDate}
              items={itemsByDate.get(serializeDateValue(calendar.selectedDate)) ?? []}
              onAddAt={onAddAt}
              onOpenItem={onOpenItem}
            />
          )}
        </TabFadeIn>
        <CalendarStatusLegend />
      </FadeIn>
    </LoadingSkeleton>
  );
}
