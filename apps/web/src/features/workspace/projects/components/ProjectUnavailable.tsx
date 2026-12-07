import { WORKSPACE_PROJECTS_MANAGEMENT_PATH } from "@/app/constants/workspaceRoutes";
import { BackLink } from "@/shared/components/BackLink";
import { EmptyState } from "@/shared/components/EmptyState";
import { ErrorBanner } from "@/shared/components/ErrorBanner";

type ProjectUnavailableProps = {
  /** Set when loading failed; otherwise the project simply wasn't found. */
  error: string | null;
  onRetry: () => void;
};

/** Shown instead of a project page when it failed to load or doesn't exist. */
export function ProjectUnavailable({ error, onRetry }: ProjectUnavailableProps) {
  return (
    <div className="space-y-3">
      <BackLink to={WORKSPACE_PROJECTS_MANAGEMENT_PATH}>Projects Management</BackLink>
      {error ? (
        <ErrorBanner message={error} onRetry={onRetry} />
      ) : (
        <EmptyState
          image="icon-empty-projects"
          title="Project not found"
          description="It may have been deleted, or the link is out of date."
        />
      )}
    </div>
  );
}
