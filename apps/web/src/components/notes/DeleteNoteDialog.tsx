import { useMutation, useQueryClient } from "@tanstack/react-query";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { deleteNote } from "@/services/notes/notesService";
import type { Note } from "@/types/notes/note";
import { showToast } from "@/utils/shared/showToast";

type DeleteNoteDialogProps = {
  note: Note;
  onClose: () => void;
  /** The note's own page leaves once it is gone */
  onDeleted?: () => void;
};

export default function DeleteNoteDialog({ note, onClose, onDeleted }: DeleteNoteDialogProps) {
  const queryClient = useQueryClient();

  // Delete the note, then refresh the project's notes and close the dialog
  const deleteMutation = useMutation({
    mutationFn: () => deleteNote(note.id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.NOTES_OF_PROJECT(note.project_id ?? "") });
      showToast("success", "Note deleted.");
      onClose();
      onDeleted?.();
    },
    onError: () => showToast("error", "Couldn't delete the note. Please try again."),
  });

  return (
    <ConfirmationModal
      title={`Delete "${note.title.trim() || "this note"}"?`}
      description="The note and its links will be removed. This can't be undone."
      confirmLabel="Delete note"
      loading={deleteMutation.isPending}
      onConfirm={() => deleteMutation.mutate()}
      onClose={onClose}
    />
  );
}
