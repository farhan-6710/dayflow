import { useCallback, useEffect, useRef, useState } from "react";

import { queryClient } from "@/lib/queryClient";
import { clearSession, getSession, saveSession, SESSION_CHANGED } from "@/lib/session";
import { AuthContext } from "@/providers/authContext";
import { fetchProfile } from "@/services/account/profilesService";
import { fetchUser, logout } from "@/services/auth/authService";
import { finishAuthLink } from "@/utils/auth/finishAuthLink";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";
import { isPasswordRecoverySession, isPasswordRecoveryUrl } from "@/utils/auth/passwordRecovery";

// Sign out on the server, then forget the session. The provider below closes the app
async function signOut() {
  await logout();
  clearSession();
}

// Keeps who is signed in, for the whole app. Read it with useAuth
export default function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [profile, setProfile] = useState(null);
  const [loading, setLoading] = useState(true);
  const [isPasswordRecovery, setIsPasswordRecovery] = useState(false);
  const signedInUserId = useRef(null);

  const clearPasswordRecovery = useCallback(() => setIsPasswordRecovery(false), []);

  const loadProfile = useCallback(async () => {
    try {
      setProfile(await fetchProfile());
    } catch (error) {
      console.error("Error loading profile:", error);
      setProfile(null);
    }
  }, []);

  // Follow the saved session: open the app for its user, or close it when there is none
  const followSession = useCallback(async () => {
    const nextUser = getSession()?.user ?? null;
    const nextUserId = nextUser?.id ?? null;
    if (nextUserId === signedInUserId.current) return; // only the tokens changed
    signedInUserId.current = nextUserId;

    // Never keep one account's data for the next person who signs in
    queryClient.clear();
    setUser(nextUser);
    if (nextUser) {
      await loadProfile();
    } else {
      setProfile(null);
      clearPasswordRecovery();
    }
  }, [clearPasswordRecovery, loadProfile]);

  // Load the user and profile again, such as after an email change. Null when that fails
  const refreshUser = useCallback(async () => {
    try {
      const nextUser = await fetchUser();
      saveSession({ ...getSession(), user: nextUser });
      setUser(nextUser);
      await loadProfile();
      return nextUser;
    } catch (error) {
      console.error("Error loading the user:", error);
      return null;
    }
  }, [loadProfile]);

  // Finish a sign-in link if the app was opened with one, then open the saved session
  useEffect(() => {
    finishAuthLink()
      .then(followSession)
      .then(() => {
        // Only a reset link that worked opens the form to choose a new password, and never for the demo account
        const session = getSession();
        setIsPasswordRecovery(
          isPasswordRecoveryUrl() && isPasswordRecoverySession(session) && !isDemoAccount(session.user),
        );
        setLoading(false);
      });

    window.addEventListener(SESSION_CHANGED, followSession);
    window.addEventListener("storage", followSession);
    return () => {
      window.removeEventListener(SESSION_CHANGED, followSession);
      window.removeEventListener("storage", followSession);
    };
  }, [followSession]);

  const value = { user, profile, loading, isPasswordRecovery, clearPasswordRecovery, refreshUser, signOut };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}
