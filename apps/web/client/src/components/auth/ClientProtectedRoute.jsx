import { useQuery } from "@tanstack/react-query";
import { Navigate, Outlet, useLocation } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";
import ErrorBanner from "@/components/shared/ErrorBanner";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { CLIENT_PORTAL_AUTH_PATH, CLIENT_PORTAL_NOT_A_CLIENT_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { checkPortalAccess } from "@/services/client-portal/clientPortalService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

// Client portal pages: only for a signed-in user who is linked to a client
export default function ClientProtectedRoute() {
  const { loading, user, isPasswordRecovery } = useAuth();
  const location = useLocation();

  // Ask the portal API if this user is someone's client. The first time, it also connects them
  const portalAccess = useQuery({
    queryKey: QUERY_KEYS.PORTAL_ACCESS,
    queryFn: checkPortalAccess,
    enabled: Boolean(user) && !loading && !isPasswordRecovery,
    meta: { keepOnNavigate: true },
    gcTime: 0, // check again each time the portal opens
  });

  if (loading) {
    return <CenteredLoading />;
  }

  if (isPasswordRecovery) {
    return <Navigate to={buildAuthUrl(CLIENT_PORTAL_AUTH_PATH, AUTH_FORM_TYPES.resetPassword)} replace />;
  }

  if (!user) {
    return <Navigate to={CLIENT_PORTAL_AUTH_PATH} state={{ from: location }} replace />;
  }

  if (portalAccess.isPending) {
    return <CenteredLoading />;
  }

  // A failed check says nothing about access, so offer to try again
  if (portalAccess.isLoadingError) {
    return (
      <main className="mx-auto flex min-h-svh max-w-lg items-center px-4">
        <div className="w-full">
          <ErrorBanner message="Couldn't open the client portal. Check your connection." onRetry={() => portalAccess.refetch()} />
        </div>
      </main>
    );
  }

  if (!portalAccess.data.has_portal_access) {
    return <Navigate to={CLIENT_PORTAL_NOT_A_CLIENT_PATH} replace />;
  }

  // The key starts every page again when another person signs in
  return <Outlet key={user.id} />;
}
