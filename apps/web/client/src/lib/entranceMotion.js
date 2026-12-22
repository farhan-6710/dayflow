/**
 * Start times for every entrance animation, so the frame and the page cascade as one sequence.
 *
 * Two lanes:
 * - frame: sidebar and header, staggered down each edge on mount.
 * - page: heading lines, then content, one queue in the order they appear. Groups overlap: each
 *   starts a fixed offset after the previous group's last start, never waiting for it to finish.
 */

/** Gap between items in the same group (frame edge, heading lines, sibling cards). */
const STAGGER_MS = { frame: 35, hero: 70, enter: 70 };
/** Offset from the previous group's last start to the next group's first start. */
const GROUP_OFFSET_MS = { hero: 90, enter: 85 };
/** Page content starts this long after the frame, so the frame leads. */
const FRAME_LEAD_MS = 80;
/** Frame items further apart than this belong to a new mount (signing in again, reopening the sheet). */
const FRAME_REMOUNT_MS = 1000;

const lastFrameStart = new Map();
let frameMountedAt = -Infinity;
let pageStartsAfter = 0;
let lastPage = null;

function frameStart(edge, now) {
  if (now - frameMountedAt > FRAME_REMOUNT_MS) {
    frameMountedAt = now;
    lastFrameStart.clear();
    pageStartsAfter = Math.max(pageStartsAfter, now + FRAME_LEAD_MS);
  }
  const previous = lastFrameStart.get(edge);
  const start = previous === undefined ? now : Math.max(now, previous + STAGGER_MS.frame);
  lastFrameStart.set(edge, start);
  return start;
}

function pageStart(kind, parent, now) {
  let start = Math.max(now, pageStartsAfter);
  if (lastPage) {
    const sameGroup = lastPage.kind === kind && (kind === "hero" || lastPage.parent === parent);
    const gap = sameGroup ? STAGGER_MS[kind] : GROUP_OFFSET_MS[lastPage.kind];
    start = Math.max(start, lastPage.start + gap);
  }
  lastPage = { kind, start, parent };
  return start;
}

/** While paused (a shutter transition covers the screen), entrances wait instead of playing unseen. */
let isPaused = false;
let waitingToResume = [];

export function pauseEntrances() {
  isPaused = true;
}

/** Lets waiting entrances schedule, in the order they mounted, so the cascade is unchanged. */
export function resumeEntrances() {
  isPaused = false;
  const waiters = waitingToResume;
  waitingToResume = [];
  waiters.forEach((resolve) => resolve());
}

export function whenEntrancesResume() {
  if (!isPaused) {
    return Promise.resolve();
  }
  return new Promise((resolve) => {
    waitingToResume = [...waitingToResume, resolve];
  });
}

/** Seconds this element should wait before it plays. */
export function entranceDelay(kind, parent) {
  const now = performance.now();
  const start = kind === "hero" || kind === "enter" ? pageStart(kind, parent, now) : frameStart(kind, now);
  return (start - now) / 1000;
}
