import { WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/app/constants/workspaceRoutes";
import { BackLink } from "@/shared/components/BackLink";
import { EmptyState } from "@/shared/components/EmptyState";
import { ErrorBanner } from "@/shared/components/ErrorBanner";

type NoteUnavailableProps = {
  /** Set when loading failed; otherwise the note (or its project) wasn't found. */
  error: string | null;
  onRetry: () => void;
  /** The project page from the URL. */
  projectPath: string;
  /** The project's name, when it loaded. */
  projectName: string | null;
};

/** Shown instead of a note page when it failed to load or doesn't exist. */
export function NoteUnavailable({ error, onRetry, projectPath, projectName }: NoteUnavailableProps) {
  if (error && !projectName) {
    return (
      <div className="space-y-3">
        <BackLink to={projectPath}>Back to project</BackLink>
        <ErrorBanner message={error} onRetry={onRetry} />
      </div>
    );
  }
  return (
    <div className="space-y-3">
      <BackLink to={projectName ? projectPath : WORKSPACE_PROJECTS_MANAGEMENT_PATH}>
        {projectName ?? "Projects Management"}
      </BackLink>
      <EmptyState image="icon-empty-notes" title="Note not found" description="It may have been deleted, or the link is out of date." />
    </div>
  );
}
