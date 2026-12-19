import { Folder } from "lucide-react";

import { resolveProjectColor } from "@/constants/projects/projectColors";
import { cn } from "@/lib/utils";

/** A folder in a circle of the project's own colour from the database, as on mobile. */
export default function ProjectChip({ color, className }) {
  return (
    <span
      aria-hidden="true"
      style={{ backgroundColor: resolveProjectColor(color) }}
      className={cn("inline-flex size-9 shrink-0 items-center justify-center rounded-full text-white select-none", className)}
    >
      <Folder className="size-1/2" strokeWidth={1.5} />
    </span>
  );
}
