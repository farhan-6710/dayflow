import { ArrowDown, ArrowUp, ChevronsUpDown } from "lucide-react";

// One column title of a table
export default function DirectoryTableColumnLabel({ column }) {
  if (!column.onSort) {
    return column.label;
  }

  let Icon = ChevronsUpDown;
  if (column.sortDirection === "asc") Icon = ArrowUp;
  if (column.sortDirection === "desc") Icon = ArrowDown;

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
