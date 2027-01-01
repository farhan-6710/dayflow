import { cn } from "@/lib/utils";

// "Active" or "Inactive" with a coloured dot
export default function ActiveStatusBadge({ active }) {
  return (
    <span
      className={cn(
        "inline-flex h-6 w-fit items-center gap-1.5 rounded-full border px-2.5 text-xs",
        active ? "border-success/25 bg-success/15 text-success-text" : "border-border bg-muted text-muted-foreground dark:text-foreground/80",
      )}
    >
      <span
        aria-hidden="true"
        className={cn("size-1.5 rounded-full", active ? "bg-success-text" : "bg-muted-foreground/60")}
      />
      {active ? "Active" : "Inactive"}
    </span>
  );
}
