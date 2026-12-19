import { format, isValid, parse } from "date-fns";

const DATE_VALUE_FORMAT = "yyyy-MM-dd";

/** Parses a `yyyy-MM-dd` value in local time; undefined when empty or invalid. */
export function parseDateValue(value) {
  if (!value) {
    return undefined;
  }
  const date = parse(value, DATE_VALUE_FORMAT, new Date());
  return isValid(date) ? date : undefined;
}

// A date as it is stored, such as "2026-12-18"
export function serializeDateValue(date) {
  return format(date, DATE_VALUE_FORMAT);
}
