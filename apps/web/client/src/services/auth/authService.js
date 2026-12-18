import { supabase } from "@/services/supabase/supabaseClient";

/** Re-fetch the user from Supabase Auth so email / new_email are up to date. */
export async function refreshCurrentUser() {
  const { data, error } = await supabase.auth.getUser();
  if (error || !data.user) {
    return null;
  }
  return syncAuthUserMetadata(data.user);
}

/**
 * Supabase updates `user.email` on email change but leaves `user_metadata.email`
 * stale. Align metadata with the confirmed login email.
 */
export async function syncAuthUserMetadata(user) {
  // Don't rewrite metadata while an email change is still pending.
  if (user.new_email) {
    return user;
  }

  const loginEmail = user.email?.trim().toLowerCase() ?? "";
  const metadataEmail = user.user_metadata?.email;
  const metaEmail =
    typeof metadataEmail === "string" ? metadataEmail.trim().toLowerCase() : "";

  // Sign-up only stores full_name: no metadata email means nothing to align.
  if (!loginEmail || !metaEmail || metaEmail === loginEmail) {
    return user;
  }

  const { data, error } = await supabase.auth.updateUser({
    data: { email: loginEmail, email_verified: true },
  });

  if (error || !data.user) {
    console.error("Failed to sync auth user_metadata.email:", error);
    return user;
  }

  return data.user;
}

/** Runs the callback on every auth state change, including the initial session. */
export function onAuthChange(
  callback,
) {
  const { data } = supabase.auth.onAuthStateChange((event, session) => {
    callback(session?.user ?? null, event);
  });

  return () => data.subscription.unsubscribe();
}

/** Finishes a PKCE sign-in (desktop deep link) by trading the callback code for a session. */
export async function exchangeOAuthCode(code) {
  const { error } = await supabase.auth.exchangeCodeForSession(code);
  return error;
}

/** This browser only. A global sign-out would end every visitor's session on the shared demo account. */
export async function signOut() {
  const { error } = await supabase.auth.signOut({ scope: "local" });
  if (error) {
    throw error;
  }
}

export async function signInWithEmail(email, password) {
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) throw error;
}

/** Creates the account. `requiresEmailConfirmation` is true until the user opens the emailed link. */
export async function signUpWithEmail(
  email,
  password,
  fullName,
  emailRedirectPath,
) {
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      data: { full_name: fullName },
      emailRedirectTo: `${window.location.origin}${emailRedirectPath}`,
    },
  });
  if (error) throw error;
  return { requiresEmailConfirmation: Boolean(data.user && !data.session) };
}

/** Resolves after the client has finished any code exchange from the current URL. */
export async function getCurrentSession() {
  const { data, error } = await supabase.auth.getSession();
  if (error) {
    throw error;
  }
  return data.session;
}
