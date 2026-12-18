import { createHash, randomBytes } from "node:crypto";

import { callSupabase } from "./supabase";

// Calls Supabase's login service with a JSON body and returns its JSON answer
export async function callAuth(path, { method, token, data } = {}) {
  const answer = await callSupabase(`/auth/v1${path}`, { method, token, body: data && JSON.stringify(data) });
  return answer.json();
}

// The part of a Supabase user that the client needs
export function toUser(user) {
  const details = user.user_metadata ?? {};
  return {
    id: user.id,
    email: user.email,
    new_email: user.new_email || null,
    created_at: user.created_at,
    full_name: details.full_name ?? details.name ?? null,
    avatar_url: details.avatar_url ?? details.picture ?? null,
    has_password: details.password_set === true || (user.identities ?? []).some((item) => item.provider === "email"),
  };
}

// What the client keeps while someone is signed in
export function toSession(answer) {
  const { access_token, refresh_token, expires_in, user } = answer;
  return { access_token, refresh_token, expires_in, user: toUser(user) };
}

// A link in an email, or a Google sign-in, comes back with a code that only works together with this
// secret. The client keeps the secret, so a stolen link is useless in another browser
export function createCodeSecret() {
  const code_verifier = randomBytes(32).toString("base64url");
  const code_challenge = createHash("sha256").update(code_verifier).digest("base64url");
  return { code_verifier, challenge: { code_challenge, code_challenge_method: "s256" } };
}
