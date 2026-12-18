import { differenceInCalendarDays } from "date-fns";

// How many dates fall in the last 7 days, minus how many fall in the 7 days before that
export function getWeekChange(dates: Date[]): number {
  const daysAgo = dates.map((date) => differenceInCalendarDays(new Date(), date));
  const lastWeek = daysAgo.filter((days) => days >= 0 && days < 7).length;
  const weekBefore = daysAgo.filter((days) => days >= 7 && days < 14).length;
  return lastWeek - weekBefore;
}
