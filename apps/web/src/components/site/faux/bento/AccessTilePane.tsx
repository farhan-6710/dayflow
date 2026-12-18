import type { ReactNode } from "react";

import { cn } from "@/lib/utils";

export default function AccessTilePane({ title, children, className }: { title: string; children: ReactNode; className?: string }) {
  return (
    <div className={cn("min-w-0 rounded-xl border border-border bg-card p-3 shadow-sm", className)}>
      <div className="px-1 pb-2 text-[11px] tracking-wide text-muted-foreground uppercase">{title}</div>
      <div className="grid gap-1">{children}</div>
    </div>
  );
}
