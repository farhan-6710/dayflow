import { GripVertical } from "lucide-react";

import { stopRowClick } from "@/utils/shared/stopRowClick";

// The grip to drag a row into a new order
export default function DragHandle({ label, handleProps }) {
  return (
    <button
      type="button"
      aria-label={label}
      onClick={stopRowClick}
      className="flex size-10 cursor-grab touch-none items-center justify-center rounded-lg text-muted-foreground outline-none hover:text-foreground focus-visible:ring-[3px] focus-visible:ring-ring/50 active:cursor-grabbing"
      {...handleProps}
    >
      <GripVertical className="size-4" aria-hidden="true" />
    </button>
  );
}
