import { WORKSPACE_CLIENTS_MANAGEMENT_PATH } from "@/constants/routes/workspaceRoutes";
import BackLink from "@/components/shared/BackLink";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";

type ClientUnavailableProps = {
  /** Set when loading failed; otherwise the client simply wasn't found. */
  error: string | null;
  onRetry: () => void;
};

/** Shown instead of a client page when it failed to load or doesn't exist. */
export default function ClientUnavailable({ error, onRetry }: ClientUnavailableProps) {
  return (
    <div className="space-y-3">
      <BackLink to={WORKSPACE_CLIENTS_MANAGEMENT_PATH}>Clients Management</BackLink>
      {error ? (
        <ErrorBanner message={error} onRetry={onRetry} />
      ) : (
        <EmptyState
          image="icon-empty-clients"
          title="Client not found"
          description="They may have been deleted, or the link is out of date."
        />
      )}
    </div>
  );
}
