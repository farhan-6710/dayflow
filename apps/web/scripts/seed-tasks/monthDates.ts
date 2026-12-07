/** Dates and times for the demo seed, in India time (the demo account's zone). */

export const TIME_ZONE = "Asia/Kolkata";

export function pad(value: number): string {
  return String(value).padStart(2, "0");
}

export function formatDate(year: number, month: number, day: number): string {
  return `${year}-${pad(month)}-${pad(day)}`;
}

export function daysInMonth(year: number, month: number): number {
  return new Date(year, month, 0).getDate();
}

export function currentYearMonth(): { year: number; month: number } {
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "numeric",
  }).formatToParts(new Date());
  const year = Number(parts.find((part) => part.type === "year")?.value);
  const month = Number(parts.find((part) => part.type === "month")?.value);
  if (!year || !month) throw new Error("Could not read the current month in Asia/Kolkata.");
  return { year, month };
}

export function resolveTargetMonth(): { year: number; month: number; days: number } {
  const now = currentYearMonth();
  const year = Number(process.env.SEED_YEAR?.trim() || now.year);
  const month = Number(process.env.SEED_MONTH?.trim() || now.month);
  if (!Number.isInteger(year) || year < 2020 || year > 2100) {
    throw new Error(`SEED_YEAR must be a year, got "${process.env.SEED_YEAR}".`);
  }
  if (!Number.isInteger(month) || month < 1 || month > 12) {
    throw new Error(`SEED_MONTH must be 1–12, got "${process.env.SEED_MONTH}".`);
  }
  const days = daysInMonth(year, month);
  if (days < 28 || days > 31) throw new Error(`Unexpected length ${days} for ${year}-${pad(month)}.`);
  return { year, month, days };
}

export function to24Hour(time: string): { hour: number; minute: number } {
  const match = time.trim().match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i);
  if (!match) return { hour: 12, minute: 0 };
  let hour = Number.parseInt(match[1]!, 10);
  const minute = Number.parseInt(match[2]!, 10);
  const period = match[3]!.toUpperCase();
  if (period === "PM" && hour !== 12) hour += 12;
  if (period === "AM" && hour === 12) hour = 0;
  return { hour, minute };
}

export function timestampFromDue(dueDate: string, dueTime: string): string {
  const { hour, minute } = to24Hour(dueTime);
  return `${dueDate}T${pad(hour)}:${pad(minute)}:00+05:30`;
}
