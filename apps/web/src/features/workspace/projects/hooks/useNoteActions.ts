import { useState } from "react";

import type { NoteSavePayload } from "@/features/workspace/projects/types/components";
import { createNote, deleteNote, updateNote } from "@/services/notesService";
import type { Note } from "@/shared/types/types";
import { showToast } from "@/shared/utils/showToast";

type UseNoteActionsOptions = {
  note: Note | null;
  projectId: string;
  userId: string;
  onUpdated: (note: Note) => void;
};

/** Save, duplicate and delete for the note page, each with its own toast. */
export function useNoteActions({ note, projectId, userId, onUpdated }: UseNoteActionsOptions) {
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deleting, setDeleting] = useState(false);

  /** Returns the new note's id when creating. Throws on failure so the editor keeps its text. */
  async function saveNote(payload: NoteSavePayload): Promise<string | null> {
    try {
      if (note) {
        onUpdated(await updateNote(note.id, payload));
        showToast("success", "Note saved.");
        return null;
      }
      const created = await createNote(userId, { project_id: projectId, ...payload });
      showToast("success", "Note created.");
      return created.id;
    } catch (saveError) {
      console.error("Failed to save note:", saveError);
      showToast("error", "Couldn't save the note. Please try again.");
      throw saveError;
    }
  }

  async function duplicateNote(): Promise<string | null> {
    if (!note) {
      return null;
    }
    try {
      const copy = await createNote(userId, {
        project_id: projectId,
        title: `${note.title} (copy)`,
        body: note.body,
        category: note.category,
      });
      showToast("success", "Note duplicated.");
      return copy.id;
    } catch (duplicateError) {
      console.error("Failed to duplicate note:", duplicateError);
      showToast("error", "Couldn't duplicate the note. Please try again.");
      return null;
    }
  }

  /** Resolves true once deleted, so the page can leave without an unsaved-changes prompt. */
  async function removeNote(): Promise<boolean> {
    if (!note) {
      return false;
    }
    setDeleting(true);
    try {
      await deleteNote(note.id);
      showToast("success", "Note deleted.");
      return true;
    } catch (deleteError) {
      console.error("Failed to delete note:", deleteError);
      showToast("error", "Couldn't delete the note. Please try again.");
      return false;
    } finally {
      setDeleting(false);
    }
  }

  return { deleteOpen, setDeleteOpen, deleting, saveNote, duplicateNote, removeNote };
}
