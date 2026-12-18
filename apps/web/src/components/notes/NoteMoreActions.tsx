import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { Copy, Trash2 } from "lucide-react";
import { useNavigate } from "react-router";

import DeleteNoteDialog from "@/components/notes/DeleteNoteDialog";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { buildProjectNotePath, buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";
import { createNote } from "@/services/notes/notesService";
import type { Note } from "@/types/notes/note";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

type NoteMoreActionsProps = {
  note: Note;
  project: Project;
};

// The "..." menu of a saved note: duplicate and delete
export default function NoteMoreActions({ note, project }: NoteMoreActionsProps) {
  const navigate = useNavigate();
  const { confirmIfDirty, leaveWithoutPrompt } = useUnsavedChangesContext();
  const [deleteOpen, setDeleteOpen] = useState(false);

  // Copy the saved note, then open the copy
  const duplicateMutation = useMutation({
    mutationFn: () =>
      createNote(project.user_id, {
        project_id: project.id,
        title: `${note.title} (copy)`,
        body: note.body,
        category: note.category,
      }),
    onSuccess: (copy) => {
      showToast("success", "Note duplicated.");
      void navigate(buildProjectNotePath(project.id, copy.id));
    },
    onError: () => showToast("error", "Couldn't duplicate the note. Please try again."),
  });

  // Unsaved changes are not copied, so ask about them first
  const duplicate = () =>
    confirmIfDirty({
      proceed: async () => {
        await duplicateMutation.mutateAsync().catch(() => undefined);
      },
    });

  return (
    <>
      <RowActionsMenu
        label="More note actions"
        actions={[
          ...(project.is_active ? [{ label: "Duplicate", icon: Copy, onSelect: duplicate }] : []),
          { label: "Delete", icon: Trash2, destructive: true, onSelect: () => setDeleteOpen(true) },
        ]}
      />
      <AnimatePresence>
        {deleteOpen && (
          <DeleteNoteDialog
            key="dialog"
            note={note}
            onClose={() => setDeleteOpen(false)}
            onDeleted={() => void leaveWithoutPrompt(() => navigate(buildProjectPath(project.id)))}
          />
        )}
      </AnimatePresence>
    </>
  );
}
