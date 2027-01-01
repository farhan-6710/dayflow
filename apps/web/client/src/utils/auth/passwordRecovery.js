import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";

/** True when the current URL is a Supabase password-recovery callback. */
export function isPasswordRecoveryUrl() {
  const search = new URLSearchParams(window.location.search);
  const hash = new URLSearchParams(window.location.hash.replace(/^#/, ""));
  return (
    search.get(AUTH_FORM_TYPE_PARAM) === AUTH_FORM_TYPES.resetPassword ||
    search.get("type") === "recovery" ||
    hash.get("type") === "recovery"
  );
}

// The server asks for no old password during this time after someone opened a reset link
const RESET_LINK_MINUTES = 60;

/**
 * True when this session came from a password reset link that was opened less than an hour ago.
 * The login token says how the user signed in, and when, in seconds.
 */
export function isPasswordRecoverySession(session) {
  if (!session) return false;

  const openedAfter = Date.now() / 1000 - RESET_LINK_MINUTES * 60;
  try {
    const claims = session.access_token.split(".")[1].replaceAll("-", "+").replaceAll("_", "/");
    return JSON.parse(atob(claims)).amr.some((item) => item.method === "recovery" && item.timestamp > openedAfter);
  } catch {
    // A token that does not say how the user signed in
    return false;
  }
}
