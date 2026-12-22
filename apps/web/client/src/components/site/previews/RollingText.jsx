import { AnimatePresence, m } from "framer-motion";

import { PREVIEW_EASE } from "@/constants/site/previewMotion";
import { cn } from "@/lib/utils";

/** Text that changes by rolling: the old value leaves upward while the new one rises in, in the same cell. */
export default function RollingText({ value, className }) {
  return (
    <span className={cn("relative inline-grid overflow-hidden align-bottom", className)}>
      <AnimatePresence initial={false}>
        <m.span
          key={value}
          className="col-start-1 row-start-1 whitespace-nowrap"
          initial={{ y: "100%", opacity: 0 }}
          animate={{ y: "0%", opacity: 1 }}
          exit={{ y: "-100%", opacity: 0 }}
          transition={{ duration: 0.45, ease: PREVIEW_EASE }}
        >
          {value}
        </m.span>
      </AnimatePresence>
    </span>
  );
}
