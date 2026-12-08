import { FileText, Trash2 } from "lucide-react";

import { buildProjectNotePath } from "@/app/constants/workspaceRoutes";
import { NOTES_GRID_CLASS } from "@/features/workspace/projects/constants/directory";
import type { ProjectNotesTableRowProps } from "@/features/workspace/projects/types/components";
import { DirectoryTableRow } from "@/shared/components/DirectoryTableRow";
import { DragHandle } from "@/shared/components/DragHandle";
import { RowActionsMenu } from "@/shared/components/RowActionsMenu";
import { useSortableRow } from "@/shared/hooks/useSortableRow";
import { cn } from "@/shared/lib/utils";

export function ProjectNotesTableRow({ projectId, note, onDelete }: ProjectNotesTableRowProps) {
  const { setNodeRef, style, handleProps, isDragging } = useSortableRow(note.id);
  const title = note.title.trim() || "Untitled note";

  return (
    <DirectoryTableRow
      ref={setNodeRef}
      style={style}
      to={buildProjectNotePath(projectId, note.id)}
      label={`Open ${title}`}
      className={cn(
        "grid grid-cols-[2.5rem_minmax(0,1fr)_2.5rem] items-center gap-x-2 px-3",
        NOTES_GRID_CLASS,
        isDragging && "z-10 opacity-70",
      )}
    >
      <DragHandle label={`Reorder ${title}`} handleProps={handleProps} />
      <p className="flex min-w-0 items-center gap-2.5">
        <FileText className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        <span className="truncate">{title}</span>
      </p>
      <div className="flex justify-end">
        <RowActionsMenu
          label={`Actions for ${title}`}
          actions={[{ label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(note) }]}
        />
      </div>
    </DirectoryTableRow>
  );
}
