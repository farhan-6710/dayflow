import { endOfDay, endOfMonth, format, isSameDay, isWithinInterval, startOfDay, startOfMonth, subMonths } from "date-fns";

import { DATE_FILTER_PERIODS } from "@/constants/shared/dateFilters";
import type { DateFilter } from "@/types/shared/dateFilters";

export type DateFilterRange = {
  from: Date;
  to: Date;
};

// The first and last moment a filter covers, or null for "All"
export function getDateFilterRange(filter: DateFilter): DateFilterRange | null {
  const today = endOfDay(new Date());

  if (filter.mode === "all") {
    return null;
  }
  if (filter.mode === "range") {
    return { from: startOfDay(filter.from), to: endOfDay(filter.to) };
  }
  if (filter.period === "this_month") {
    return { from: startOfMonth(today), to: today };
  }
  if (filter.period === "last_month") {
    const lastMonth = subMonths(today, 1);
    return { from: startOfMonth(lastMonth), to: endOfMonth(lastMonth) };
  }
  return { from: startOfMonth(subMonths(today, 2)), to: today };
}

export function formatDateFilterLabel(filter: DateFilter): string {
  if (filter.mode === "all") {
    return "All";
  }
  if (filter.mode === "period") {
    return DATE_FILTER_PERIODS.find((period) => period.id === filter.period)?.label ?? "All";
  }
  const from = format(filter.from, "MMM d, yyyy");
  return isSameDay(filter.from, filter.to) ? from : `${from} – ${format(filter.to, "MMM d, yyyy")}`;
}

// Whether a saved date and time falls inside the filter. "All" keeps everything.
export function isInDateFilter(value: string, filter: DateFilter): boolean {
  const range = getDateFilterRange(filter);
  return !range || isWithinInterval(new Date(value), { start: range.from, end: range.to });
}
