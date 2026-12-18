import { useMutation } from "@tanstack/react-query";
import { Loader2 } from "lucide-react";
import { Link, Navigate, useLocation, useNavigate } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";
import DayflowImage from "@/components/shared/DayflowImage";
import ErrorBanner from "@/components/shared/ErrorBanner";
import { Button } from "@/components/ui/button";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { CLIENT_PORTAL_AUTH_PATH, CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { useAuth } from "@/hooks/auth/useAuth";
import { resolveClientPortalProfile } from "@/services/client-portal/clientPortalService";
import { showToast } from "@/utils/shared/showToast";

const NO_MATCH =
  "Still no match. Ask your provider to check that your client email matches your login email exactly.";
const CHECK_FAILED = "Couldn't check your client profile. Check your connection and try again.";

export default function NotAClientPage() {
  const { user, loading, refreshUser, signOut } = useAuth();
  const navigate = useNavigate();

  // Why the portal sent the user here, if linking failed
  const { state } = useLocation();
  const linkError = (state as { linkError?: string | null } | null)?.linkError;

  // Look for a matching client again, and open the portal when there is one
  const retryMutation = useMutation({
    mutationFn: async () => {
      await refreshUser();
      return resolveClientPortalProfile();
    },
    onSuccess: (client) => {
      if (client) void navigate(CLIENT_PORTAL_DASHBOARD_PATH, { replace: true });
    },
  });

  // Sign out and go back to the sign-in page
  const signOutMutation = useMutation({
    mutationFn: signOut,
    onSuccess: () => navigate(CLIENT_PORTAL_AUTH_PATH, { replace: true }),
    onError: () => showToast("error", "Couldn't sign you out. Check your connection and try again."),
  });

  // While the session is loading, show the spinner
  if (loading) {
    return <CenteredLoading />;
  }

  // If nobody is signed in, go to the sign-in page
  if (!user) {
    return <Navigate to={CLIENT_PORTAL_AUTH_PATH} replace />;
  }

  // Render the page, with the newest problem above the buttons
  return (
    <main className="mx-auto flex min-h-svh max-w-lg flex-col items-center justify-center gap-5 px-4 py-8 text-center">
      <DayflowImage name="illo-not-a-client" className="w-52 max-w-full" />
      <div className="space-y-2">
        <h1 className="text-3xl text-balance">This account isn't linked to a client</h1>
        <p className="text-muted-foreground text-pretty">
          No active client profile matches {user.email}. Ask your provider to add you with this
          email, or open the workspace if you run your own {BRAND_NAME} account.
        </p>
      </div>
      <div className="w-full text-left empty:hidden">
        {retryMutation.isIdle && linkError && <ErrorBanner message={linkError} />}
        {retryMutation.isError && <ErrorBanner message={CHECK_FAILED} />}
        {retryMutation.isSuccess && !retryMutation.data && <ErrorBanner message={NO_MATCH} />}
      </div>
      <div className="flex flex-wrap items-center justify-center gap-2">
        <Button size="lg" disabled={retryMutation.isPending} onClick={() => retryMutation.mutate()}>
          {retryMutation.isPending && <Loader2 className="animate-spin" aria-hidden="true" />}
          Try linking again
        </Button>
        <Button asChild size="lg" variant="outline">
          <Link to={WORKSPACE_DASHBOARD_PATH}>Open workspace</Link>
        </Button>
        <Button size="lg" variant="ghost" onClick={() => signOutMutation.mutate()}>
          Sign out
        </Button>
      </div>
    </main>
  );
}
