import { FileText, Trash2 } from "lucide-react";

import DirectoryTableRow from "@/components/shared/DirectoryTableRow";
import DragHandle from "@/components/shared/DragHandle";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { NOTES_GRID_CLASS } from "@/constants/projects/directory";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";
import { useSortableRow } from "@/hooks/shared/useSortableRow";
import { cn } from "@/lib/utils";
import type { Note } from "@/types/notes/note";

type ProjectNotesTableRowProps = {
  projectId: string;
  note: Note;
  onDelete: (note: Note) => void;
};

export default function ProjectNotesTableRow({ projectId, note, onDelete }: ProjectNotesTableRowProps) {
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
