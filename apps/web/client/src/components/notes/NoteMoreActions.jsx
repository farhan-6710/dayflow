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
import { showToast } from "@/utils/shared/showToast";

// The "..." menu of a saved note: duplicate and delete
export default function NoteMoreActions({ note, project }) {
  const navigate = useNavigate();
  const { askBeforeLeaving, leaveWithoutAsking } = useUnsavedChangesContext();
  const [deleteOpen, setDeleteOpen] = useState(false);

  // Copy the saved note, then open the copy
  const duplicateMutation = useMutation({
    mutationFn: () =>
      createNote({
        project_id: project.id,
        title: `${note.title} (copy)`,
        body: note.body,
        category: note.category,
      }),
    onSuccess: (copy) => {
      showToast("success", "Note duplicated.");
      navigate(buildProjectNotePath(project.id, copy.id));
    },
    onError: (error) => showToast("error", error.message),
  });

  // Unsaved changes are not copied, so ask about them first
  const duplicate = () =>
    askBeforeLeaving({
      proceed: async () => {
        await duplicateMutation.mutateAsync().catch(() => undefined);
      },
    });

  return (
    <>
      <RowActionsMenu
        label="More note actions"
        isPending={duplicateMutation.isPending}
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
            onDeleted={() => leaveWithoutAsking(() => navigate(buildProjectPath(project.id)))}
          />
        )}
      </AnimatePresence>
    </>
  );
}
