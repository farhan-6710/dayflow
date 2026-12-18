import type { ReactNode } from "react";

import { cn } from "@/lib/utils";

/** Small status pill; `tone` colours it. */
export default function FauxPill({ children, tone = "muted", className }: { children: ReactNode; tone?: "muted" | "accent" | "success"; className?: string }) {
  return (
    <span
      className={cn(
        "inline-flex flex-none items-center rounded-full px-2 py-0.5 text-[11px] leading-[1.3] font-medium transition-colors duration-300",
        tone === "accent" && "bg-chart-1/12 text-chart-1",
        tone === "success" && "bg-success/12 text-success-text",
        tone === "muted" && "bg-muted/60 text-muted-foreground",
        className,
      )}
    >
      {children}
    </span>
  );
}
