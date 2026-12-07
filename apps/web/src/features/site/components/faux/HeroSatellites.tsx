import { useEffect, useRef, useState, type ReactNode } from "react";
import { AnimatePresence, m, useInView, useReducedMotion } from "framer-motion";
import { BellRing, CheckCircle2, Phone } from "lucide-react";

import { HeroNotificationRow, type HeroNotice } from "@/features/site/components/faux/HeroNotificationRow";
import { HeroTimeTracker } from "@/features/site/components/faux/HeroTimeTracker";
import { FAUX_EASE } from "@/features/site/constants/fauxMotion";

/** The satellites arrive after the window has risen in. */
const ENTER_DELAY = 1.1;
const TICK_MS = 1000;
const TIMER_START_SECONDS = 42 * 60 + 10;
const NOTIFY_EVERY_MS = 3400;
const VISIBLE_NOTIFICATIONS = 2;

const NOTICES: HeroNotice[] = [
  { icon: BellRing, title: "Send weekly invoice", meta: "Reminder · 10:00 AM" },
  { icon: CheckCircle2, title: "Homepage copy is done", meta: "Task · Brand refresh" },
  { icon: Phone, title: "Atlas Coffee raised a call", meta: "Client portal · Fri" },
];

/** Ticks while on screen and motion is allowed; held still otherwise. */
function useLiveCounter(stepMs: number, active: boolean) {
  const [count, setCount] = useState(0);
  useEffect(() => {
    if (!active) return;
    const id = window.setInterval(() => setCount((value) => value + 1), stepMs);
    return () => window.clearInterval(id);
  }, [active, stepMs]);
  return count;
}

function Satellite({ children, className, delay }: { children: ReactNode; className: string; delay: number }) {
  return (
    <m.div
      initial={{ opacity: 0, y: 14 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.7, ease: FAUX_EASE, delay }}
      className={className}
    >
      {children}
    </m.div>
  );
}

/**
 * Two faux cards straddling the hero window's edges on wide screens: a time tracker ticking on the left
 * and notifications arriving on the right, newest on top, the oldest leaving as each new one lands.
 */
export function HeroSatellites() {
  const ref = useRef<HTMLDivElement>(null);
  const inView = useInView(ref);
  const reduced = useReducedMotion();
  const live = inView && !reduced;
  const elapsed = useLiveCounter(TICK_MS, live);
  const arrivals = useLiveCounter(NOTIFY_EVERY_MS, live);

  // The newest notice is the one after the last to arrive; ids keep each row's exit animation.
  const visible = Array.from({ length: VISIBLE_NOTIFICATIONS }, (_, offset) => {
    const id = arrivals + VISIBLE_NOTIFICATIONS - 1 - offset;
    return { id, notice: NOTICES[id % NOTICES.length] };
  });

  return (
    <div ref={ref} aria-hidden="true" className="pointer-events-none absolute inset-0 z-10 hidden lg:block">
      <Satellite delay={ENTER_DELAY} className="absolute top-[38%] left-4 xl:-left-8">
        <HeroTimeTracker seconds={TIMER_START_SECONDS + elapsed} />
      </Satellite>
      <Satellite delay={ENTER_DELAY + 0.25} className="absolute top-[12%] right-4 w-72 xl:-right-8">
        <AnimatePresence initial={false}>
          {visible.map(({ id, notice }) => (
            <HeroNotificationRow key={id} notice={notice} />
          ))}
        </AnimatePresence>
      </Satellite>
    </div>
  );
}
