import { DESKTOP_OAUTH_BRIDGE_PATH } from "@/constants/routes/oauthRoutes";
import { getCodeVerifier, saveSession } from "@/lib/session";
import { exchangeCode } from "@/services/auth/authService";

// Google and the links in our emails open the app with a code in the address. Trade it for a session
async function exchangeCodeInAddress() {
  const url = new URL(window.location.href);
  const code = url.searchParams.get("code");
  const codeVerifier = getCodeVerifier();

  // The desktop bridge page passes its code on to the desktop app
  if (!code || !codeVerifier || url.pathname === DESKTOP_OAUTH_BRIDGE_PATH) return;

  url.searchParams.delete("code");
  window.history.replaceState(window.history.state, "", url);
  try {
    saveSession(await exchangeCode({ code, code_verifier: codeVerifier }));
  } catch (error) {
    // An old or used link. The page then shows its signed-out state
    console.error("The sign-in link did not work:", error);
  }
}

let finished = null;

// A code works once, so every caller waits for the same exchange
export function finishAuthLink() {
  finished ??= exchangeCodeInAddress();
  return finished;
}
