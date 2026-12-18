import { useEffect, useRef, useState } from "react";
import { useReducedMotion } from "framer-motion";

import { REVEAL_EASE, REVEAL_MARGIN } from "@/constants/site/siteMotion";

/** One IntersectionObserver for every reveal on the page. */
const callbacks = new Map();

let observer = null;

function watch(element, onEnter) {
  observer ??= new IntersectionObserver(
    (records) => {
      for (const record of records) {
        if (!record.isIntersecting) continue;
        callbacks.get(record.target)?.();
        callbacks.delete(record.target);
        observer?.unobserve(record.target);
      }
    },
    { rootMargin: REVEAL_MARGIN, threshold: 0 },
  );
  callbacks.set(element, onEnter);
  observer.observe(element);
  return () => {
    callbacks.delete(element);
    observer?.unobserve(element);
  };
}

;

/**
 * Eatrrite's scroll reveal: starts faded, low and blurred, and eases to rest once its top passes
 * a quarter of the screen. Plain CSS transitions; reduced motion shows it at once.
 */
export default function BlurInAppear({ as: Tag = "div", delay, duration, y, immediate = false, ...rest }) {
  const ref = useRef(null);
  const reducedMotion = useReducedMotion();
  const [shown, setShown] = useState(false);

  useEffect(() => {
    if (immediate) {
      const frame = requestAnimationFrame(() => setShown(true));
      return () => cancelAnimationFrame(frame);
    }
    const element = ref.current;
    return element ? watch(element, () => setShown(true)) : undefined;
  }, [immediate]);

  const timing = `${duration}s ${REVEAL_EASE} ${delay}s`;
  const style = reducedMotion
    ? {}
    : {
        opacity: shown ? 1 : 0,
        transform: shown ? "none" : `translateY(${y}px)`,
        filter: shown ? "blur(0px)" : "blur(8px)",
        transition: `opacity ${timing}, transform ${timing}, filter ${timing}`,
      };

  return <Tag ref={ref} style={style} {...rest} />;
}
