import { useMemo, useState } from "react";
import { addDays, addMonths, addWeeks, format, isSameDay, isSameMonth, isSameWeek } from "date-fns";
import { useSearchParams } from "react-router";

import { CALENDAR_VIEWS } from "@/constants/my-calendar/calendar";
import { formatWeekTitle } from "@/utils/my-calendar/calendarGrid";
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
  const view = CALENDAR_VIEWS.find((item) => item.value === viewParam)?.value ?? "month";
  const selectedDate = useMemo(() => parseDateValue(dateParam) ?? new Date(), [dateParam]);
  // What the month and week views show. Paging moves this without changing the selected day.
  const [shownDate, setShownDate] = useState(selectedDate);

  function updateParams(date, nextView) {
    setSearchParams({ [DATE_PARAM]: serializeDateValue(date), [VIEW_PARAM]: nextView }, { replace: true });
  }

  function selectDate(date) {
    updateParams(date, view);
    setShownDate(date);
  }

  function setView(nextView) {
    updateParams(selectedDate, nextView);
    setShownDate(selectedDate);
  }

  function step(direction) {
    if (view === "day") {
      selectDate(addDays(selectedDate, direction));
    } else {
      setShownDate(view === "month" ? addMonths(shownDate, direction) : addWeeks(shownDate, direction));
    }
  }

  const today = new Date();
  const titles = {
    month: format(shownDate, "MMMM yyyy"),
    week: formatWeekTitle(shownDate),
    day: format(selectedDate, "EEEE, d MMMM yyyy"),
  };
  const showsToday = {
    month: isSameMonth(shownDate, today),
    week: isSameWeek(shownDate, today),
    day: isSameDay(selectedDate, today),
  };

  return {
    view,
    setView,
    title: titles[view],
    shownDate,
    goPrevious: () => step(-1),
    goNext: () => step(1),
    // Left out when today is already on screen
    goToday: showsToday[view] ? undefined : () => selectDate(today),
    selectedDate,
    selectDate,
  };
}
