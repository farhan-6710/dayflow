import { useCallback, useEffect, useMemo, useState } from "react";

import { AuthContext } from "@/providers/authContext";
import { fetchProfile } from "@/services/account/profilesService";
import { queryClient } from "@/lib/queryClient";
import { onAuthChange, refreshCurrentUser, signOut, syncAuthUserMetadata } from "@/services/auth/authService";
import { isPasswordRecoveryUrl } from "@/utils/auth/passwordRecovery";

/** Same account and no change worth a re-render (keeps the user object stable across auth events). */
function isSameUser(current, next) {
  return current?.id === next.id && current.email === next.email && current.updated_at === next.updated_at;
}

export default function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [profile, setProfile] = useState(null);
  const [loading, setLoading] = useState(true);
  const [isPasswordRecovery, setIsPasswordRecovery] = useState(isPasswordRecoveryUrl);

  const loadProfile = useCallback(async () => {
    try {
      setProfile(await fetchProfile());
    } catch (error) {
      console.error("Error loading profile:", error);
      setProfile(null);
    }
  }, []);

  const refreshProfile = useCallback(async () => {
    if (user) {
      await loadProfile();
    }
  }, [user, loadProfile]);

  const refreshUser = useCallback(async () => {
    const nextUser = await refreshCurrentUser();
    setUser(nextUser);
    if (nextUser) {
      await loadProfile();
    } else {
      setProfile(null);
    }
    return nextUser;
  }, [loadProfile]);

  const clearPasswordRecovery = useCallback(() => setIsPasswordRecovery(false), []);

  useEffect(() => {
    let active = true;

    const unsubscribe = onAuthChange((nextUser, event) => {
      if (event === "PASSWORD_RECOVERY") {
        setIsPasswordRecovery(true);
      }

      if (event === "SIGNED_OUT") {
        clearPasswordRecovery();
        // Never keep one account's data for the next person who signs in
        queryClient.clear();
        setUser(null);
        setProfile(null);
        setLoading(false);
        return;
      }

      // Token refresh does not change identity: avoid re-sync loops.
      if (event === "TOKEN_REFRESHED") {
        setLoading(false);
        return;
      }

      if (!nextUser) {
        if (event === "INITIAL_SESSION") {
          setUser(null);
          setProfile(null);
          setLoading(false);
        }
        return;
      }

      void (async () => {
        // Don't call updateUser during recovery: it can consume the session
        // before the user has set a new password.
        const syncedUser = event === "PASSWORD_RECOVERY" ? nextUser : await syncAuthUserMetadata(nextUser);
        if (!active) {
          return;
        }

        setUser((current) => (isSameUser(current, syncedUser) ? current : syncedUser));

        await loadProfile();
        setLoading(false);
      })();
    });

    return () => {
      active = false;
      unsubscribe();
    };
  }, [clearPasswordRecovery, loadProfile]);

  const value = useMemo(
    () => ({
      user,
      profile,
      loading,
      isPasswordRecovery,
      clearPasswordRecovery,
      refreshProfile,
      refreshUser,
      signOut,
    }),
    [user, profile, loading, isPasswordRecovery, clearPasswordRecovery, refreshProfile, refreshUser],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}
