import { ArrowDown, ArrowUp, ChevronsUpDown } from "lucide-react";

import type { DirectoryTableColumn } from "@/types/shared/directoryTable";

export default function DirectoryTableColumnLabel({ column }: { column: DirectoryTableColumn }) {
  if (!column.onSort) {
    return column.label;
  }
  const Icon = column.sortDirection === "asc" ? ArrowUp : column.sortDirection === "desc" ? ArrowDown : ChevronsUpDown;
  return (
    <button
      type="button"
      onClick={column.onSort}
      className="inline-flex min-h-6 items-center gap-1.5 rounded-sm outline-none hover:text-foreground focus-visible:ring-[3px] focus-visible:ring-ring/50"
    >
      {column.label}
      <Icon className="size-3.5" aria-hidden="true" />
    </button>
  );
}
