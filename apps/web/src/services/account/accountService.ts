import { supabase } from "@/services/supabase/supabaseClient";

/** Changes to the signed-in user's own login: password, email and display name. Each one throws when it fails. */

export async function requestPasswordReset(
  email: string,
  redirectPath: string,
): Promise<void> {
  const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
    redirectTo: `${window.location.origin}${redirectPath}`,
  });
  if (error) throw error;
}

export async function updatePassword(password: string): Promise<void> {
  const { error } = await supabase.auth.updateUser({
    password,
    data: { password_set: true },
  });
  if (error) throw error;
}

/**
 * Requests an email change; Supabase emails confirmation links. With secure email
 * change, both inboxes must confirm before `user.email` updates.
 */
export async function updateEmail(email: string, redirectPath: string): Promise<void> {
  const { error } = await supabase.auth.updateUser(
    { email: email.trim().toLowerCase() },
    { emailRedirectTo: `${window.location.origin}${redirectPath}` },
  );
  if (error) throw error;
}

/** Keeps auth `user_metadata.full_name` in sync with the profile display name. */
export async function updateAuthDisplayName(fullName: string): Promise<void> {
  const { error } = await supabase.auth.updateUser({ data: { full_name: fullName.trim() } });
  // The profile is already saved by now, so this only gets logged
  if (error) console.error("Failed to sync auth display name:", error);
}
