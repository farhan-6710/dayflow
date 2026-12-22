// Supabase keeps the logins and the note images. Only the server talks to it
export const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_KEY = process.env.SUPABASE_PUBLISHABLE_KEY;
if (!SUPABASE_URL || !SUPABASE_KEY) {
  throw new Error("SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY is missing. Add both to apps/web/server/.env.");
}

const TIMEOUT_MS = 20_000;

// Clearer words for the login problems people meet most
const MESSAGES = {
  email_not_confirmed: "Please confirm your email. Check your inbox for the confirmation link.",
  invalid_credentials: "That email and password don't match. Check them and try again.",
};

// Supabase answers 403 for these, but for the client they mean "sign in again"
const ENDED_SESSION = ["bad_jwt", "session_not_found", "user_not_found"];

// Calls Supabase. `token` is the user's login token. Throws an error with a message that is safe to show
export async function callSupabase(path, { method = "POST", token, type = "application/json", body } = {}) {
  const headers = { apikey: SUPABASE_KEY, "Content-Type": type };
  if (token) headers.Authorization = `Bearer ${token}`;
  const signal = AbortSignal.timeout(TIMEOUT_MS);
  const answer = await fetch(`${SUPABASE_URL}${path}`, { method, headers, body, signal });
  if (answer.ok) return answer;

  const problem = await answer.json().catch(() => null);
  const message = MESSAGES[problem?.error_code] ?? problem?.msg ?? problem?.error ?? problem?.message;
  const error = new Error(message ?? `Supabase answered ${answer.status}`);
  error.status = ENDED_SESSION.includes(problem?.error_code) ? 401 : answer.status;
  error.publicMessage = message;
  throw error;
}
