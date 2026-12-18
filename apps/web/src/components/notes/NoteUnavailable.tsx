import type { Project } from "@/types/projects/project";
import { buildProjectPath, WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import BackLink from "@/components/shared/BackLink";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";

type NoteUnavailableProps = {
  /** Set when loading failed; otherwise the note (or its project) wasn't found. */
  error: string | null;
  onRetry: () => void;
  projectId: string;
  /** Null when the project itself was not found */
  project: Project | null;
};

/** Shown instead of a note page when it failed to load or doesn't exist. */
export default function NoteUnavailable({ error, onRetry, projectId, project }: NoteUnavailableProps) {
  // Loading failed
  if (error) {
    return (
      <div className="space-y-3">
        <BackLink to={buildProjectPath(projectId)}>Back to project</BackLink>
        <ErrorBanner message={error} onRetry={onRetry} />
      </div>
    );
  }

  // The note, or its project, does not exist
  return (
    <div className="space-y-3">
      {project ? (
        <BackLink to={buildProjectPath(project.id)}>{project.name}</BackLink>
      ) : (
        <BackLink to={WORKSPACE_PROJECTS_MANAGEMENT_PATH}>Projects Management</BackLink>
      )}
      <EmptyState image="icon-empty-notes" title="Note not found" description="It may have been deleted, or the link is out of date." />
    </div>
  );
}
