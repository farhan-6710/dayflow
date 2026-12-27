import { endOfMonth, format, isSameDay, startOfMonth, subMonths } from "date-fns";

import { DATE_FILTER_PERIODS } from "@/constants/shared/dateFilters";
import { serializeDateValue } from "@/utils/shared/dateValue";

// The first and last day of a filter, such as "2026-12-01", as the server needs them. "All" has none
export function getDateFilterDays(filter) {
  const today = new Date();
  const toDays = (from, to) => ({ from: serializeDateValue(from), to: serializeDateValue(to) });

  if (filter.mode === "all") return {};
  if (filter.mode === "range") return toDays(filter.from, filter.to);
  if (filter.period === "this_month") return toDays(startOfMonth(today), today);
  if (filter.period === "last_month") {
    const lastMonth = subMonths(today, 1);
    return toDays(startOfMonth(lastMonth), endOfMonth(lastMonth));
  }
  return toDays(startOfMonth(subMonths(today, 2)), today);
}

export function formatDateFilterLabel(filter) {
  if (filter.mode === "all") {
    return "All";
  }
  if (filter.mode === "period") {
    return DATE_FILTER_PERIODS.find((period) => period.id === filter.period)?.label ?? "All";
  }
  const from = format(filter.from, "MMM d, yyyy");
  return isSameDay(filter.from, filter.to) ? from : `${from} – ${format(filter.to, "MMM d, yyyy")}`;
}
