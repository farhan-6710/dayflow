import { useCallback, useMemo, useState } from "react";
import { useParams } from "react-router";

import { fetchClients } from "@/services/clientsService";
import { deleteNote, fetchNotesByProject, reorderNotes } from "@/services/notesService";
import {
  createProjectReferenceLink,
  deleteProjectReferenceLink,
  fetchProjectReferenceLinks,
  updateProjectReferenceLink,
} from "@/services/projectReferenceLinksService";
import { useProjectStatusActions } from "@/features/workspace/projects/hooks/useProjectStatusActions";
import { fetchProjectById } from "@/services/projectsService";
import { useAuth } from "@/shared/hooks/useAuth";
import { useLoadData } from "@/shared/hooks/useLoadData";
import type { Note, Project, ProjectReferenceLink } from "@/shared/types/types";
import { reorderItems } from "@/shared/utils/reorderItems";
import { showToast } from "@/shared/utils/showToast";

export function useProjectDetail() {
  const { user } = useAuth();
  const userId = user?.id;
  const { id: projectId = "" } = useParams<{ id: string }>();
  const [editOpen, setEditOpen] = useState(false);

  const loader = useCallback(async () => {
    const [project, notes, links, clients] = await Promise.all([
      fetchProjectById(projectId),
      fetchNotesByProject(projectId),
      fetchProjectReferenceLinks(projectId),
      fetchClients(userId ?? ""),
    ]);
    return { project: project?.user_id === userId ? project : null, notes, links, clients };
  }, [projectId, userId]);
  const { data, loading, error, reload, setData } = useLoadData(userId ? loader : null, "Couldn't load this project.");

  const project = data?.project ?? null;
  const notes = useMemo(() => data?.notes ?? [], [data]);

  function setNotes(update: (current: Note[]) => Note[]) {
    setData((current) => ({ ...current, notes: update(current.notes) }));
  }

  function setProject(updated: Project) {
    setData((current) => ({ ...current, project: updated }));
  }

  const statusActions = useProjectStatusActions(project, setProject);

  const setLinks = useCallback(
    (update: (current: ProjectReferenceLink[]) => ProjectReferenceLink[]) => {
      setData((current) => ({ ...current, links: update(current.links) }));
    },
    [setData],
  );

  const linksApi = useMemo(
    () => ({
      create: (input: { url: string; label: string | null }) =>
        createProjectReferenceLink(userId ?? "", projectId, input),
      update: updateProjectReferenceLink,
      remove: deleteProjectReferenceLink,
    }),
    [userId, projectId],
  );

  async function handleDeleteNote(note: Note) {
    try {
      await deleteNote(note.id);
      setNotes((current) => current.filter((entry) => entry.id !== note.id));
      showToast("success", "Note deleted.");
    } catch (deleteError) {
      console.error("Failed to delete note:", deleteError);
      showToast("error", "Couldn't delete the note. Please try again.");
      throw deleteError;
    }
  }

  async function handleReorderNotes(visibleOrderedIds: string[]) {
    const previous = notes;
    const next = reorderItems(notes, visibleOrderedIds);
    setNotes(() => next.items);
    try {
      await reorderNotes(next.orderedIds);
    } catch (reorderError) {
      console.error("Failed to save note order:", reorderError);
      setNotes(() => previous);
      showToast("error", "Couldn't save the new order. Check your connection and try again.");
    }
  }

  return {
    project,
    notes,
    links: data?.links ?? [],
    clients: data?.clients ?? [],
    loading,
    error,
    reload,
    editOpen,
    setEditOpen,
    ...statusActions,
    setProject,
    setLinks,
    linksApi,
    handleDeleteNote,
    handleReorderNotes,
  };
}
