import { useId } from "react";
import { m } from "framer-motion";

import { cn } from "@/lib/utils";

/** The speed of every switch between tabs. The same as on mobile (`app_motion.dart`). */
const SLIDE = { duration: 0.25, ease: [0.22, 1, 0.36, 1] };

/** The mark of the selected tab, such as a pill or a line. Render it only in that tab, and it slides there from the last one. */
// id: the same for all tabs of one group. Left out, the mark does not slide.
// radius: in px, so the corners keep their shape while the mark changes width.
export default function SlidingTabIndicator({ id, radius = 14, className }) {
  // New in every tab and the same until the next one, so the mark moves between tabs but not when the page around it moves
  const tabId = useId();

  return (
    <m.span
      layoutId={id}
      layoutDependency={tabId}
      transition={SLIDE}
      style={{ borderRadius: radius }}
      aria-hidden="true"
      className={cn("pointer-events-none absolute inset-0 -z-10", className)}
    />
  );
}
