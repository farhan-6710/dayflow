import { pool } from "./db";

const RESET_LINK_MINUTES = 60;

// The saved hash of the user's password. Empty for someone who only signs in with Google
export async function getPasswordHash(userId) {
  const { rows } = await pool.query("SELECT encrypted_password FROM auth.users WHERE id = $1", [userId]);
  return rows[0]?.encrypted_password;
}

// Compare a password with the saved hash. Supabase saves bcrypt hashes, which Bun can check.
// Signing in to check it would start an extra session
export async function isPasswordCorrect(password, hash) {
  return typeof password === "string" && password !== "" && (await Bun.password.verify(password, hash));
}

// True for an hour after someone signed in with a password reset link. Supabase writes the way
// of signing in, and its time in seconds, in the login token
export function cameFromResetLink(login) {
  const openedAfter = Date.now() / 1000 - RESET_LINK_MINUTES * 60;
  return (login.amr ?? []).some((item) => item.method === "recovery" && item.timestamp > openedAfter);
}
