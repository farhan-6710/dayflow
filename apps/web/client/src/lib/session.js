// The signed-in user and their login tokens, kept in this browser. Every tab shares the same copy
const SESSION_KEY = "DF-session";
const CODE_VERIFIER_KEY = "DF-code-verifier";

// Tells AuthProvider in this tab. Other tabs hear about it through the browser's "storage" event
export const SESSION_CHANGED = "df-session-changed";

export function getSession() {
  return JSON.parse(localStorage.getItem(SESSION_KEY));
}

// Signs in. expires_at follows this device's clock, so a wrong clock does no harm
export function saveSession(session) {
  const expires_at = session.expires_at ?? Date.now() + session.expires_in * 1000;
  localStorage.setItem(SESSION_KEY, JSON.stringify({ ...session, expires_at }));
  window.dispatchEvent(new Event(SESSION_CHANGED));
}

// Signs out
export function clearSession() {
  localStorage.removeItem(SESSION_KEY);
  window.dispatchEvent(new Event(SESSION_CHANGED));
}

// The secret that belongs to the last email link or Google sign-in. Its code only works together with this
export const getCodeVerifier = () => localStorage.getItem(CODE_VERIFIER_KEY);
export const saveCodeVerifier = (codeVerifier) => localStorage.setItem(CODE_VERIFIER_KEY, codeVerifier);
