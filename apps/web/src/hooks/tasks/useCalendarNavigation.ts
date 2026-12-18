import { useMemo, useState } from "react";
import { addDays, addMonths, addWeeks, format, isSameDay, isSameMonth, isSameWeek } from "date-fns";
import { useSearchParams } from "react-router";

import { CALENDAR_VIEWS, type CalendarView } from "@/constants/tasks/calendar";
import { formatWeekTitle } from "@/utils/tasks/calendarGrid";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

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
  const titles = {
    month: format(cursorDate, "MMMM yyyy"),
    week: formatWeekTitle(cursorDate),
    day: format(selectedDate, "EEEE, d MMMM yyyy"),
  };
  const showsToday = {
    month: isSameMonth(cursorDate, today),
    week: isSameWeek(cursorDate, today),
    day: isSameDay(selectedDate, today),
  };

  return {
    view,
    setView,
    title: titles[view],
    cursorDate,
    goPrevious: () => step(-1),
    goNext: () => step(1),
    // Left out when today is already on screen
    goToday: showsToday[view] ? undefined : () => selectDate(today),
    selectedDate,
    selectDate,
  };
}
