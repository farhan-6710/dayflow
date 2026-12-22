import { m } from "framer-motion";

import { PREVIEW_EASE } from "@/constants/site/previewMotion";
import { cn } from "@/lib/utils";

/** A row that opens its own height as it arrives, carrying the rows below it down. */
export default function ExpandingRow({ show, children, className }) {
  return (
    <m.div
      initial={false}
      animate={show ? { height: "auto", opacity: 1 } : { height: 0, opacity: 0 }}
      transition={{ height: { duration: 0.5, ease: PREVIEW_EASE }, opacity: { duration: 0.35, delay: show ? 0.12 : 0 } }}
      className={cn("overflow-hidden", className)}
      aria-hidden={!show}
    >
      {children}
    </m.div>
  );
}
