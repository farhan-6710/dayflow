import type { AuthError } from "@supabase/supabase-js";

import { supabase } from "@/services/supabaseClient";

/** Changes to the signed-in user's own login: password, email and display name. */

export async function requestPasswordReset(
  email: string,
  redirectPath: string,
): Promise<AuthError | null> {
  const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
    redirectTo: `${window.location.origin}${redirectPath}`,
  });
  return error;
}

export async function updatePassword(password: string): Promise<AuthError | null> {
  const { error } = await supabase.auth.updateUser({
    password,
    data: { password_set: true },
  });
  return error;
}

/**
 * Requests an email change; Supabase emails confirmation links. With secure email
 * change, both inboxes must confirm before `user.email` updates.
 */
export async function updateEmail(email: string, redirectPath: string): Promise<AuthError | null> {
  const { error } = await supabase.auth.updateUser(
    { email: email.trim().toLowerCase() },
    { emailRedirectTo: `${window.location.origin}${redirectPath}` },
  );
  return error;
}

/** Keeps auth `user_metadata.full_name` in sync with the profile display name. */
export async function updateAuthDisplayName(fullName: string): Promise<AuthError | null> {
  const { error } = await supabase.auth.updateUser({ data: { full_name: fullName.trim() } });
  return error;
}
