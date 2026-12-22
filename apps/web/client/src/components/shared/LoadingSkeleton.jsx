import { useContext, useLayoutEffect, useRef } from "react";
import "@aejkatappaja/phantom-ui";

import { SkeletonContext } from "@/lib/skeletonContext";

/**
 * Loading state: phantom-ui measures the real layout inside and shimmers over it. Once loaded it
 * renders only the children, because its host clips overflow, which would clip card edges.
 * A LoadingSkeleton inside another adds nothing, so a whole screen can wrap parts that have their own.
 */
// loading: leave it out on a skeleton, which is always loading
export default function LoadingSkeleton({ loading = true, className, children }) {
  const nested = useContext(SkeletonContext);
  const hostRef = useRef(null);

  // phantom-ui only draws an element's child elements, which loses the text of something like an
  // icon beside a title. Mark those as one block. Runs before it measures, on its next microtask.
  useLayoutEffect(() => {
    for (const element of hostRef.current?.querySelectorAll("*") ?? []) {
      const hasText = [...element.childNodes].some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim());
      if (hasText && element.children.length > 0) {
        element.setAttribute("data-shimmer-no-children", "");
      }
    }
  });

  if (nested || !loading) {
    return children;
  }

  return (
    <SkeletonContext.Provider value={true}>
      <phantom-ui
        ref={hostRef}
        loading
        className={className}
        background-color="var(--muted)"
        shimmer-color="color-mix(in oklab, var(--card) 70%, transparent)"
        fallback-radius={6}
      >
        {children}
      </phantom-ui>
    </SkeletonContext.Provider>
  );
}
