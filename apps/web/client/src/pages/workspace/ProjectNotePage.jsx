import { useQuery } from "@tanstack/react-query";
import { useParams } from "react-router";

import NoteDetailsPanel from "@/components/notes/NoteDetailsPanel";
import NotePageHeader from "@/components/notes/NotePageHeader";
import NoteUnavailable from "@/components/notes/NoteUnavailable";
import ProjectNoteEditor from "@/components/notes/ProjectNoteEditor";
import ProjectNoteSkeleton from "@/components/notes/ProjectNoteSkeleton";
import ReferenceLinksSection from "@/components/reference-links/ReferenceLinksSection";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { usePageBreadcrumbs } from "@/hooks/layout/usePageBreadcrumbs";
import { cn } from "@/lib/utils";
import {
  createNoteLink,
  deleteNoteLink,
  fetchNoteLinks,
  updateNoteLink,
} from "@/services/notes/noteLinksService";
import { fetchNoteById } from "@/services/notes/notesService";
import { fetchProjectById } from "@/services/projects/projectsService";

// One note with its editor and links. Also used for a new note
export default function ProjectNotePage() {
  const { user } = useAuth();

  // Get the project and note ids from the URL. The note id "new" opens an empty note
  const { id: projectId = "", noteId = "new" } = useParams();
  const isNew = noteId === "new";

  // Fetch the project using the projects API
  const projectQuery = useQuery({
    queryKey: QUERY_KEYS.PROJECT(projectId),
    queryFn: () => fetchProjectById(projectId),
  });

  // Fetch the note using the notes API
  const noteQuery = useQuery({
    queryKey: QUERY_KEYS.NOTE(noteId),
    queryFn: () => fetchNoteById(noteId),
    enabled: !isNew,
  });

  // Fetch the note's reference links using the note links API
  const links = useQuery({
    queryKey: QUERY_KEYS.LINKS_OF_NOTE(noteId),
    queryFn: () => fetchNoteLinks(noteId),
    enabled: !isNew,
  });

  // Only the owner opens a project here, and the note has to be in that project
  const project = projectQuery.data?.user_id === user?.id ? projectQuery.data : null;
  const note = noteQuery.data?.project_id === projectId ? noteQuery.data : null;

  const heading = isNew ? "New note" : note?.title.trim() || "Note";
  usePageBreadcrumbs(project ? [{ label: project.name, to: buildProjectPath(projectId) }, { label: heading }] : []);

  // Load everything that failed again
  const retry = () => {
    if (projectQuery.isError) projectQuery.refetch();
    if (noteQuery.isError) noteQuery.refetch();
    if (links.isError) links.refetch();
  };

  // If something could not be loaded, show the error message
  if (projectQuery.isLoadingError || noteQuery.isLoadingError || links.isLoadingError) {
    return <NoteUnavailable error="Couldn't load this note." onRetry={retry} projectId={projectId} project={null} />;
  }

  // While the data is loading, show the page's skeleton. A new note only waits for the project
  if (projectQuery.isPending || (!isNew && (noteQuery.isPending || links.isPending))) {
    return <ProjectNoteSkeleton />;
  }

  // If the project or the note does not exist, say so
  if (!project || (!note && !isNew)) {
    return <NoteUnavailable error={null} onRetry={retry} projectId={projectId} project={project ?? null} />;
  }

  // Render the note page
  return (
    <>
      <NotePageHeader heading={heading} project={project} note={note} />
      <div className={cn("grid min-w-0 items-start gap-4", !isNew && "xl:grid-cols-[minmax(0,1fr)_22rem]")}>
        {/* The key starts the editor again from the saved text after each save */}
        <ProjectNoteEditor key={note?.updated_at ?? "new"} note={note} project={project} />
        {note && (
          <div className="grid min-w-0 grid-cols-1 gap-4">
            <NoteDetailsPanel note={note} />
            <ReferenceLinksSection
              links={links.data ?? []}
              canEdit={project.is_active}
              ownerLabel="note"
              queryKey={QUERY_KEYS.LINKS_OF_NOTE(note.id)}
              createLink={(input) => createNoteLink({ note_id: note.id, ...input })}
              updateLink={updateNoteLink}
              deleteLink={deleteNoteLink}
            />
          </div>
        )}
      </div>
    </>
  );
}
