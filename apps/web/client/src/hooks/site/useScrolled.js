import { useState } from "react";
import { useMotionValueEvent, useScroll } from "framer-motion";

import { HEADER_SCROLL_OFFSET } from "@/constants/site/siteMotion";

/** True once the window has scrolled past the header's offset. */
export function useScrolled() {
  const { scrollY } = useScroll();
  const [scrolled, setScrolled] = useState(() => scrollY.get() > HEADER_SCROLL_OFFSET);
  useMotionValueEvent(scrollY, "change", (y) => setScrolled(y > HEADER_SCROLL_OFFSET));
  return scrolled;
}
