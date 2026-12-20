import { cn } from "@/lib/utils";

/** What the icon's colour says: orange needs you, green is done or active. */
const TONE_CLASS = {
  neutral: "text-foreground",
  brand: "text-brand-text",
  success: "text-success-text",
};

/** An icon in a quiet bordered tile, the same on every card. */
export default function IconTile({ icon: Icon, tone = "neutral", className }) {
  return (
    <span
      data-shimmer-no-children
      className={cn(
        "flex size-10 shrink-0 items-center justify-center rounded-lg border border-border bg-background",
        TONE_CLASS[tone],
        className,
      )}
    >
      <Icon className="size-[1.125rem]" aria-hidden="true" />
    </span>
  );
}
