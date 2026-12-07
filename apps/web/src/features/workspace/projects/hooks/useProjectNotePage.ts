import { useCallback, useMemo } from "react";
import { useNavigate, useParams } from "react-router";

import { buildProjectNotePath, buildProjectPath } from "@/app/constants/workspaceRoutes";
import { useNoteActions } from "@/features/workspace/projects/hooks/useNoteActions";
import {
  createNoteReferenceLink,
  deleteNoteReferenceLink,
  fetchNoteReferenceLinks,
  updateNoteReferenceLink,
} from "@/services/noteReferenceLinksService";
import { fetchNoteById } from "@/services/notesService";
import { fetchProjectById } from "@/services/projectsService";
import { useUnsavedChangesContext } from "@/shared/unsaved-changes/unsavedChangesContext";
import { useAuth } from "@/shared/hooks/useAuth";
import { useLoadData } from "@/shared/hooks/useLoadData";
import type { NoteReferenceLink } from "@/shared/types/types";

const NEW_NOTE_ID = "new";

export function useProjectNotePage() {
  const { user } = useAuth();
  const userId = user?.id;
  const { id: projectId = "", noteId = NEW_NOTE_ID } = useParams<{ id: string; noteId: string }>();
  const isDraft = noteId === NEW_NOTE_ID;
  const navigate = useNavigate();
  const { leaveWithoutPrompt } = useUnsavedChangesContext();
  const projectPath = buildProjectPath(projectId);

  const loader = useCallback(async () => {
    const [project, note, links] = await Promise.all([
      fetchProjectById(projectId),
      isDraft ? null : fetchNoteById(noteId),
      isDraft ? [] : fetchNoteReferenceLinks(noteId),
    ]);
    return {
      project: project?.user_id === userId ? project : null,
      note: note?.project_id === projectId ? note : null,
      links,
    };
  }, [projectId, noteId, isDraft, userId]);
  const { data, loading, error, reload, setData } = useLoadData(userId ? loader : null, "Couldn't load this note.");

  const note = data?.note ?? null;

  const setLinks = useCallback(
    (update: (current: NoteReferenceLink[]) => NoteReferenceLink[]) => {
      setData((current) => ({ ...current, links: update(current.links) }));
    },
    [setData],
  );

  const linksApi = useMemo(
    () => ({
      create: (input: { url: string; label: string | null }) => createNoteReferenceLink(userId ?? "", noteId, input),
      update: updateNoteReferenceLink,
      remove: deleteNoteReferenceLink,
    }),
    [userId, noteId],
  );

  const noteActions = useNoteActions({
    note,
    projectId,
    userId: userId ?? "",
    onUpdated: (updated) => setData((current) => ({ ...current, note: updated })),
  });

  return {
    project: data?.project ?? null,
    note,
    isDraft,
    links: data?.links ?? [],
    loading,
    error,
    reload,
    projectPath,
    setLinks,
    linksApi,
    ...noteActions,
    leaveWithoutPrompt,
    goToNote: (id: string, replace = false) => navigate(buildProjectNotePath(projectId, id), { replace }),
    goToProject: () => navigate(projectPath),
  };
}
