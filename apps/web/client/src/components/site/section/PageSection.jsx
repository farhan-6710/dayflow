import FloatingIcons from "@/components/site/section/FloatingIcons";
import { cn } from "@/lib/utils";

/** One website section: alternating paper tone, bottom hairline, faint drifting icons behind. */
// tone: `card` is the lighter paper, `paper` the page background: sections alternate between them.
// defer: skip drawing it until it nears the screen. Not for sections with sticky or scroll-driven parts.
export default function PageSection({ id, tone, icons, defer = false, className, children }) {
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
