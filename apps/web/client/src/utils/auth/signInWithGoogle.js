import { OAUTH_CALLBACK_MESSAGE_TYPE, OAUTH_CALLBACK_PATH } from "@/constants/routes/oauthRoutes";
import { getSession, saveCodeVerifier } from "@/lib/session";
import { startGoogleLogin } from "@/services/auth/authService";
import { buildDesktopOAuthBridgeUrl, openDesktopOAuth } from "@/utils/auth/oauthDesktop";
import { isDesktopApp } from "@/utils/shared/platform";

const POPUP_NAME = "dayflow-oauth";
const POPUP_FEATURES = "popup=yes,width=500,height=700,left=100,top=80,scrollbars=yes,resizable=yes";
const CLOSED_CHECK_MS = 400;

// Wait until the popup reports back or is closed. The popup itself saves the session
function waitForPopup(popup) {
  return new Promise((resolve) => {
    const finish = (result) => {
      window.removeEventListener("message", onMessage);
      window.clearInterval(closedCheck);
      popup.close();
      resolve(result);
    };

    const onMessage = (event) => {
      if (event.origin === window.location.origin && event.data?.type === OAUTH_CALLBACK_MESSAGE_TYPE) {
        finish(event.data.success ? { ok: true } : { ok: false, message: event.data.error });
      }
    };

    const closedCheck = window.setInterval(() => {
      if (popup.closed) finish(getSession() ? { ok: true } : { ok: false, cancelled: true });
    }, CLOSED_CHECK_MS);

    window.addEventListener("message", onMessage);
  });
}

// Sign in with Google: in a popup on the web, in the system browser on desktop
export async function signInWithGoogle(redirectPath) {
  const isDesktop = isDesktopApp();

  // Opened before the request, because browsers block popups that do not follow a click at once
  const popup = isDesktop ? null : window.open("", POPUP_NAME, POPUP_FEATURES);
  if (!isDesktop && !popup) return { ok: false, popupBlocked: true };

  try {
    const { url, code_verifier } = await startGoogleLogin({
      redirect_to: isDesktop
        ? buildDesktopOAuthBridgeUrl(redirectPath)
        : `${window.location.origin}${OAUTH_CALLBACK_PATH}?${new URLSearchParams({ next: redirectPath })}`,
    });
    saveCodeVerifier(code_verifier);
    if (isDesktop) return await openDesktopOAuth(url);

    popup.location.href = url;
    return await waitForPopup(popup);
  } catch (error) {
    popup?.close();
    return { ok: false, message: error.message };
  }
}
