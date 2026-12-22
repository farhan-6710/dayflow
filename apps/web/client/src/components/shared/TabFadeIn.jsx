import { useLayoutEffect, useRef } from "react";
import { useReducedMotion } from "framer-motion";

/** The look of `FadeIn`, quicker. The same speed as on mobile (`app_motion.dart`). */
const HIDDEN = { opacity: 0, transform: "translateY(12px)", filter: "blur(6px)" };
const SHOWN = { opacity: 1, transform: "none", filter: "none" };
const TIMING = { duration: 400, easing: "cubic-bezier(0.22, 1, 0.36, 1)" };

/** Around what a tab shows: it comes in softly each time `tab` changes. Nothing inside is rebuilt, so drafts and searches stay. */
export default function TabFadeIn({ tab, ...props }) {
  const ref = useRef(null);
  const lastTab = useRef(tab);
  const reducedMotion = useReducedMotion();

  // Before the new content is painted, so it never flashes
  useLayoutEffect(() => {
    if (lastTab.current === tab) return;
    lastTab.current = tab;
    if (!reducedMotion) ref.current.animate([HIDDEN, SHOWN], TIMING);
  }, [tab, reducedMotion]);

  return <div ref={ref} {...props} />;
}
