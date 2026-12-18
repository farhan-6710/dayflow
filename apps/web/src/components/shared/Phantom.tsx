import { useContext, useLayoutEffect, useRef, type ReactNode } from "react";
import "@aejkatappaja/phantom-ui";

import { SkeletonContext } from "@/lib/skeletonContext";

type PhantomProps = {
  /** Leave it out on a skeleton, which is always loading */
  loading?: boolean;
  className?: string;
  children: ReactNode;
};

/**
 * Loading state: phantom-ui measures the real layout inside and shimmers over it. Once loaded it
 * renders only the children, because its host clips overflow, which would clip card edges.
 * A Phantom inside another adds nothing, so a whole screen can wrap parts that have their own.
 */
export default function Phantom({ loading = true, className, children }: PhantomProps) {
  const nested = useContext(SkeletonContext);
  const hostRef = useRef<HTMLElement>(null);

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
