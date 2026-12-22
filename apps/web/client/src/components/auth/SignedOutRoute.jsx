import { Navigate, Outlet, useLocation, useSearchParams } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";
import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { requestedPath } from "@/utils/auth/authUrlParams";

// The sign-in pages: someone already signed in goes straight to their dashboard
// homePath: the dashboard of this portal
export default function SignedOutRoute({ homePath }) {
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
    return <Navigate to={requestedPath(location.state, homePath)} replace />;
  }

  return <Outlet />;
}
