import { useQuery } from "@tanstack/react-query";
import { Navigate, Outlet, useLocation } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { CLIENT_PORTAL_AUTH_PATH, CLIENT_PORTAL_NOT_A_CLIENT_PATH } from "@/constants/routes/clientPortalRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import ClientPortalProvider from "@/providers/ClientPortalProvider";
import { resolveClientPortalProfile } from "@/services/client-portal/clientPortalService";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

// Client portal pages: only for a signed-in user who is linked to a client
export default function ClientProtectedRoute() {
  const { loading, user, isPasswordRecovery } = useAuth();
  const location = useLocation();

  // Find the client this user signs in as, and link them the first time
  const client = useQuery({
    queryKey: QUERY_KEYS.CLIENT_PROFILE(user?.id ?? ""),
    queryFn: resolveClientPortalProfile,
    enabled: Boolean(user) && !loading && !isPasswordRecovery,
    meta: { keepOnNavigate: true },
    retry: false, // the service already tries three times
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

  if (client.isPending) {
    return <CenteredLoading />;
  }

  if (!client.data) {
    const linkError = client.error ? client.error.message || "Failed to link client profile." : null;
    return <Navigate to={CLIENT_PORTAL_NOT_A_CLIENT_PATH} state={{ linkError }} replace />;
  }

  return (
    <ClientPortalProvider client={client.data}>
      <Outlet />
    </ClientPortalProvider>
  );
}
