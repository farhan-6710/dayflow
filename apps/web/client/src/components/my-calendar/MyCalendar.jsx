import { PanelWaves } from "@/components/shared/Art";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TabReveal from "@/components/shared/TabReveal";
import CalendarStatusLegend from "@/components/my-calendar/CalendarStatusLegend";
import CalendarToolbar from "@/components/my-calendar/CalendarToolbar";
import CalendarDayView from "@/components/my-calendar/CalendarDayView";
import CalendarMonthView from "@/components/my-calendar/CalendarMonthView";
import CalendarWeekView from "@/components/my-calendar/CalendarWeekView";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import { serializeDateValue } from "@/utils/shared/dateValue";

// The big panel: toolbar, then the month, week or day view
export default function MyCalendar({ isLoading, calendar, itemsByDate, onAddAt, onOpenItem }) {
  return (
    <Phantom loading={isLoading} className="min-h-0">
      <Reveal
        as="section"
        className={cn(
          panelClassName,
          "flex h-[min(40rem,82dvh)] min-w-0 flex-col overflow-hidden p-3 sm:p-5 xl:h-full xl:min-h-0",
        )}
      >
        <PanelWaves />
        <CalendarToolbar
          title={calendar.title}
          view={calendar.view}
          onViewChange={calendar.setView}
          onPrevious={calendar.goPrevious}
          onNext={calendar.goNext}
          onToday={calendar.goToday}
        />
        <TabReveal tab={calendar.view} className="flex min-h-0 flex-1 flex-col">
          {calendar.view === "month" && (
            <CalendarMonthView
              month={calendar.cursorDate}
              selectedDate={calendar.selectedDate}
              itemsByDate={itemsByDate}
              onSelectDate={calendar.selectDate}
            />
          )}
          {calendar.view === "week" && (
            <CalendarWeekView
              cursor={calendar.cursorDate}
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
        </TabReveal>
        <CalendarStatusLegend />
      </Reveal>
    </Phantom>
  );
}
