import { Navigate, Outlet, useLocation, useSearchParams } from "react-router";

import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import CenteredLoading from "@/components/shared/CenteredLoading";
import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { requestedPath } from "@/utils/auth/authUrlParams";

// Workspace sign-in page: someone already signed in goes straight to the dashboard
export default function PublicRoute() {
  const { loading, user, isPasswordRecovery } = useAuth();
  const location = useLocation();
  const [searchParams] = useSearchParams();
  const isResetPasswordForm =
    searchParams.get(AUTH_FORM_TYPE_PARAM) === AUTH_FORM_TYPES.resetPassword;

  if (loading) {
    return <CenteredLoading />;
  }

  // Recovery sessions are authenticated: stay on /auth so the user can set a password.
  if (user && !isPasswordRecovery && !isResetPasswordForm) {
    return <Navigate to={requestedPath(location.state, WORKSPACE_DASHBOARD_PATH)} replace />;
  }

  return <Outlet />;
}
