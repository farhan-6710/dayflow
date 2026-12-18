import type { ReactNode } from "react";

import FloatingIcons from "@/components/site/section/FloatingIcons";
import { cn } from "@/lib/utils";
import type { FloatingIconItem } from "@/types/site/site";

type PageSectionProps = {
  id?: string;
  /** `card` is the lighter paper, `paper` the page background: sections alternate between them. */
  tone: "card" | "paper";
  icons: FloatingIconItem[];
  /** Skip drawing it until it nears the screen. Not for sections with sticky or scroll-driven parts. */
  defer?: boolean;
  className?: string;
  children: ReactNode;
};

/** One website section: alternating paper tone, bottom hairline, faint drifting icons behind. */
export default function PageSection({ id, tone, icons, defer = false, className, children }: PageSectionProps) {
  return (
    <section
      id={id}
      className={cn(
        // Overflow stays visible so sticky children (the features rail) can pin.
        "relative border-b border-border py-20",
        tone === "card" ? "bg-card" : "bg-background",
        defer && "defer-section",
        className,
      )}
    >
      <FloatingIcons items={icons} />
      <div className="site-container relative z-10">{children}</div>
    </section>
  );
}
