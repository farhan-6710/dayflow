import { useMemo, useState } from "react";
import { addDays, addMonths, addWeeks, format, isSameDay, isSameMonth, isSameWeek } from "date-fns";
import { useSearchParams } from "react-router";

import { CALENDAR_VIEWS, type CalendarView } from "@/features/workspace/tasks/constants/calendar";
import { formatWeekTitle } from "@/features/workspace/tasks/utils/calendarGrid";
import { parseDateValue, serializeDateValue } from "@/shared/utils/dateValue";

const DATE_PARAM = "date";
const VIEW_PARAM = "view";

/**
 * Which day is selected and which month, week or day is shown. The selected day and view live in
 * the URL (`?date=&view=`), so a refresh or shared link opens the same place.
 */
export function useCalendarNavigation() {
  const [searchParams, setSearchParams] = useSearchParams();
  const dateParam = searchParams.get(DATE_PARAM);
  const viewParam = searchParams.get(VIEW_PARAM);
  const view: CalendarView = CALENDAR_VIEWS.find((item) => item.value === viewParam)?.value ?? "month";
  const selectedDate = useMemo(() => parseDateValue(dateParam) ?? new Date(), [dateParam]);
  // What the month and week views show. Paging moves this without changing the selected day.
  const [cursorDate, setCursorDate] = useState(selectedDate);

  function updateParams(date: Date, nextView: CalendarView) {
    setSearchParams({ [DATE_PARAM]: serializeDateValue(date), [VIEW_PARAM]: nextView }, { replace: true });
  }

  function selectDate(date: Date) {
    updateParams(date, view);
    setCursorDate(date);
  }

  function setView(nextView: CalendarView) {
    updateParams(selectedDate, nextView);
    setCursorDate(selectedDate);
  }

  function step(direction: 1 | -1) {
    if (view === "day") {
      selectDate(addDays(selectedDate, direction));
    } else {
      setCursorDate(view === "month" ? addMonths(cursorDate, direction) : addWeeks(cursorDate, direction));
    }
  }

  const today = new Date();
  const showingToday =
    view === "month" ? isSameMonth(cursorDate, today) : view === "week" ? isSameWeek(cursorDate, today) : isSameDay(selectedDate, today);
  const title =
    view === "month"
      ? format(cursorDate, "MMMM yyyy")
      : view === "week"
        ? formatWeekTitle(cursorDate)
        : format(selectedDate, "EEEE, d MMMM yyyy");

  return {
    view,
    setView,
    title,
    cursorDate,
    goPrevious: () => step(-1),
    goNext: () => step(1),
    goToday: showingToday ? undefined : () => selectDate(today),
    selectedDate,
    selectedKey: serializeDateValue(selectedDate),
    selectDate,
  };
}
