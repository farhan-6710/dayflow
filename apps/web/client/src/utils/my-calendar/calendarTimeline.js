import { formatTimeLabel } from "@/constants/shared/times";
import {
  BLOCK_MINUTES,
  TIMELINE_END_HOUR,
  TIMELINE_HOUR_HEIGHT_PX,
  TIMELINE_START_HOUR,
} from "@/constants/my-calendar/calendar";

/** Reads the stored "10:00 AM" text, and "14:30" should any older row use it. */
function parseTimeToMinutes(time) {
  const match = time?.trim().match(/^(\d{1,2}):(\d{2})\s*(AM|PM)?$/i);
  if (!match) {
    return null;
  }
  const [, hour, minute, meridiem] = match;
  const period = meridiem?.toUpperCase();
  const hour24 = period ? (Number(hour) % 12) + (period === "PM" ? 12 : 0) : Number(hour);
  return hour24 * 60 + Number(minute);
}

export function formatEndTime(time) {
  const start = parseTimeToMinutes(time);
  if (start === null) {
    return null;
  }
  const end = (start + BLOCK_MINUTES) % (24 * 60);
  return formatTimeLabel(Math.floor(end / 60), end % 60);
}

export function formatTimeRange(time) {
  const end = formatEndTime(time);
  return end ? `${time} – ${end}` : null;
}

/** Whether the item can sit on the timeline: it needs a readable time inside the visible hours. */
function timelineStart(item) {
  const start = parseTimeToMinutes(item.time);
  return start !== null && start >= TIMELINE_START_HOUR * 60 && start < TIMELINE_END_HOUR * 60 ? start : null;
}

// Calendar items without a time, which the timeline shows on top
export function itemsWithoutTime(items) {
  return items.filter((item) => timelineStart(item) === null);
}

/** Places a day's calendar items on the timeline. Items that overlap share the width, so none hides another. */
export function positionItems(items) {
  const entries = items
    .map((item) => ({ item, start: timelineStart(item) }))
    .filter((entry) => entry.start !== null)
    .sort((a, b) => a.start - b.start);

  const positioned = [];
  let cluster = [];
  let columnEnds = [];

  const flush = () => {
    for (const { item, start, column } of cluster) {
      positioned.push({
        item,
        topPx: ((start - TIMELINE_START_HOUR * 60) / 60) * TIMELINE_HOUR_HEIGHT_PX,
        heightPx: (BLOCK_MINUTES / 60) * TIMELINE_HOUR_HEIGHT_PX,
        leftPercent: (column / columnEnds.length) * 100,
        widthPercent: 100 / columnEnds.length,
      });
    }
    cluster = [];
    columnEnds = [];
  };

  for (const entry of entries) {
    if (columnEnds.length > 0 && entry.start >= Math.max(...columnEnds)) {
      flush();
    }
    const free = columnEnds.findIndex((end) => end <= entry.start);
    const column = free === -1 ? columnEnds.length : free;
    columnEnds[column] = entry.start + BLOCK_MINUTES;
    cluster.push({ ...entry, column });
  }
  flush();
  return positioned;
}
