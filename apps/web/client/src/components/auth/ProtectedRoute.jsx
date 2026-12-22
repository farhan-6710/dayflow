import { Navigate, Outlet, useLocation } from "react-router";

import { WORKSPACE_AUTH_PATH } from "@/constants/routes/workspaceRoutes";
import CenteredLoading from "@/components/shared/CenteredLoading";
import { AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

// Workspace pages: only for a signed-in user
export default function ProtectedRoute() {
  const { loading, user, isPasswordRecovery } = useAuth();
  const location = useLocation();

  if (loading) {
    return <CenteredLoading />;
  }

  if (isPasswordRecovery) {
    return <Navigate to={buildAuthUrl(WORKSPACE_AUTH_PATH, AUTH_FORM_TYPES.resetPassword)} replace />;
  }

  if (!user) {
    return <Navigate to={WORKSPACE_AUTH_PATH} state={{ from: location }} replace />;
  }

  // The key starts every page again when another person signs in
  return <Outlet key={user.id} />;
}
