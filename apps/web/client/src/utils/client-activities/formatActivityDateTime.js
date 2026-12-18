import { format } from "date-fns";

import { parseDateValue } from "@/utils/shared/dateValue";

export function formatActivityDateTime(date, time) {
  const parsed = parseDateValue(date);
  return `${parsed ? format(parsed, "MMM d, yyyy") : date} · ${time}`;
}
