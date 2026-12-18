import { useQuery } from "@tanstack/react-query";

import { DEFAULT_USER_SETTINGS } from "@/constants/settings/userSettings";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchUserSettings } from "@/services/settings/userSettingsService";
import { readSavedSettings, writeSavedSettings } from "@/utils/settings/savedSettings";

// The signed-in user's on/off settings. Until they load, the last ones used in this browser
export function useUserSettings() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  const query = useQuery({
    queryKey: QUERY_KEYS.USER_SETTINGS(userId),
    queryFn: async () => {
      const settings = (await fetchUserSettings(userId)) ?? DEFAULT_USER_SETTINGS;
      writeSavedSettings(settings);
      return settings;
    },
    enabled: Boolean(user),
    meta: { keepOnNavigate: true },
    staleTime: Infinity, // only this app changes them, so one load is enough
  });

  return { settings: query.data ?? readSavedSettings(), isError: query.isError, refetch: query.refetch };
}
