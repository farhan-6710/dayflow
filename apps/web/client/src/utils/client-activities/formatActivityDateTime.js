import { format } from "date-fns";

import { parseDateValue } from "@/utils/shared/dateValue";

// "2026-12-18" and "10:00 AM" become "Dec 18, 2026 · 10:00 AM"
export function formatActivityDateTime(date, time) {
  const parsed = parseDateValue(date);
  return `${parsed ? format(parsed, "MMM d, yyyy") : date} · ${time}`;
}
