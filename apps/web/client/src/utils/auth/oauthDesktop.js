import { openUrl } from "@tauri-apps/plugin-opener";

import { DESKTOP_OAUTH_BRIDGE_PATH, DESKTOP_OAUTH_CALLBACK_SCHEME } from "@/constants/routes/oauthRoutes";
import { getCodeVerifier, saveSession } from "@/lib/session";
import { exchangeCode } from "@/services/auth/authService";
import { BRAND_SITE_URL } from "@/constants/brand/brandManifest";

const DESKTOP_OAUTH_TIMEOUT_MS = 5 * 60 * 1000;

let pendingResolve = null;
let pendingTimeout = null;

function clearDesktopOAuthWait() {
  if (pendingTimeout) {
    clearTimeout(pendingTimeout);
    pendingTimeout = null;
  }
  pendingResolve = null;
}

function finishDesktopOAuth(result) {
  if (!pendingResolve) {
    return;
  }
  const resolve = pendingResolve;
  clearDesktopOAuthWait();
  resolve(result);
}

/** Opens Google OAuth in the system browser and waits for the deep-link callback. */
export async function openDesktopOAuth(oauthUrl) {
  return new Promise((resolve) => {
    clearDesktopOAuthWait();
    pendingResolve = resolve;

    pendingTimeout = setTimeout(() => {
      finishDesktopOAuth({ ok: false, cancelled: true });
    }, DESKTOP_OAUTH_TIMEOUT_MS);

    openUrl(oauthUrl).catch(() => {
      finishDesktopOAuth({
        ok: false,
        message: "Could not open your browser for Google sign-in.",
      });
    });
  });
}

/** Handles `dayflow://auth/callback?...` from the Tauri deep-link plugin. */
export async function handleDesktopOAuthCallback(rawUrl) {
  if (!rawUrl.startsWith(DESKTOP_OAUTH_CALLBACK_SCHEME)) {
    return;
  }

  const parsed = new URL(rawUrl);
  const oauthError =
    parsed.searchParams.get("error_description") ?? parsed.searchParams.get("error");

  if (oauthError) {
    finishDesktopOAuth({ ok: false, message: oauthError });
    return;
  }

  const code = parsed.searchParams.get("code");
  if (!code) {
    finishDesktopOAuth({ ok: false, message: "Missing OAuth code in callback." });
    return;
  }

  try {
    saveSession(await exchangeCode({ code, code_verifier: getCodeVerifier() }));
    finishDesktopOAuth({ ok: true });
  } catch (error) {
    finishDesktopOAuth({ ok: false, message: error.message });
  }
}

export function buildDesktopOAuthBridgeUrl(nextPath) {
  const origin = import.meta.env.VITE_APP_ORIGIN ?? BRAND_SITE_URL;
  const url = new URL(DESKTOP_OAUTH_BRIDGE_PATH, origin);
  url.searchParams.set("next", nextPath);
  return url.toString();
}
