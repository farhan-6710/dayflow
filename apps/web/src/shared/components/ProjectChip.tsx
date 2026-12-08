import type { CSSProperties } from "react";

import { resolveProjectColor } from "@/shared/constants/projectColors";
import { cn } from "@/shared/lib/utils";
import { getInitials } from "@/shared/utils/authUserDisplay";

type ProjectChipProps = {
  name: string;
  color: string;
  className?: string;
};

/** The project's initials in its own colour from the database (as its theme shade, see projectColors.ts) on a card surface. */
export function ProjectChip({ name, color, className }: ProjectChipProps) {
  return (
    <span
      aria-hidden="true"
      style={{ "--chip": resolveProjectColor(color) } as CSSProperties}
      className={cn(
        "inline-flex size-9 shrink-0 items-center justify-center rounded-full border-2 border-(--chip)/60 bg-card text-sm text-(--chip) shadow-sm select-none",
        className,
      )}
    >
      {getInitials(name)}
    </span>
  );
}
