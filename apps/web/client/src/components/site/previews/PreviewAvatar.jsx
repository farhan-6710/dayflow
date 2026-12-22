import { cn } from "@/lib/utils";

const AVATAR_TONES = {
  orange: "bg-chart-1/15 text-chart-1",
  green: "bg-success/15 text-success-text",
  stone: "bg-chart-4/30 text-foreground",
};

/** Initials in a tinted disc; each named person keeps one tone. */
export default function PreviewAvatar({
  initials,
  tone,
  className,
}) {
  return (
    <span
      className={cn(
        "flex size-7 flex-none items-center justify-center rounded-full text-[11px] font-semibold tracking-wide",
        AVATAR_TONES[tone],
        className,
      )}
    >
      {initials}
    </span>
  );
}
