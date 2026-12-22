import { useEffect } from "react";
import { useNavigate, useSearchParams } from "react-router";

import { OAUTH_CALLBACK_MESSAGE_TYPE } from "@/constants/routes/oauthRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import CenteredLoading from "@/components/shared/CenteredLoading";
import { getSession } from "@/lib/session";
import { finishAuthLink } from "@/utils/auth/finishAuthLink";
import { formatAuthErrorMessage } from "@/utils/auth/formatAuthErrorMessage";
import { safeNextPath } from "@/utils/auth/authUrlParams";
import { showToast } from "@/utils/shared/showToast";

/** Reports to the window that opened this popup. False when opened directly (no opener). */
function notifyOpener(success, error) {
  const opener = window.opener;
  if (!opener || opener.closed) {
    return false;
  }
  opener.postMessage({ type: OAUTH_CALLBACK_MESSAGE_TYPE, success, error }, window.location.origin);
  window.close();
  return true;
}

// Google returns here after sign-in. AuthProvider trades the code in the address for a session;
// this waits for that, then reports back. Only shows a spinner
export default function OAuthCallbackPage() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const nextPath = safeNextPath(searchParams.get("next"), WORKSPACE_DASHBOARD_PATH);
  const oauthError = searchParams.get("error_description") ?? searchParams.get("error");

  // Wait for the session, then close the popup or open the app
  useEffect(() => {
    let active = true;

    function finish(success, error) {
      if (!active || notifyOpener(success, error)) {
        return;
      }
      if (error) {
        showToast("error", formatAuthErrorMessage(error));
      }
      navigate(nextPath, { replace: true });
    }

    if (oauthError) {
      finish(false, oauthError);
    } else {
      finishAuthLink().then(() =>
        getSession() ? finish(true) : finish(false, "Sign-in didn't complete. Please try again."),
      );
    }

    return () => {
      active = false;
    };
  }, [navigate, nextPath, oauthError]);

  return <CenteredLoading />;
}
