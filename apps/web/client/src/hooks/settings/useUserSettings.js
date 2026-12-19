import { useQuery } from "@tanstack/react-query";

import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchUserSettings } from "@/services/settings/userSettingsService";
import { readSavedSettings, writeSavedSettings } from "@/utils/settings/savedSettings";

// The signed-in user's on/off settings. Until they load, the last ones used in this browser
export function useUserSettings() {
  const { user } = useAuth();

  // Fetch the settings using the settings API
  const query = useQuery({
    queryKey: QUERY_KEYS.USER_SETTINGS,
    queryFn: async () => {
      const settings = await fetchUserSettings();
      writeSavedSettings(settings);
      return settings;
    },
    enabled: Boolean(user),
    meta: { keepOnNavigate: true },
    staleTime: Infinity, // only this app changes them, so one load is enough
  });

  return {
    settings: query.data ?? readSavedSettings(),
    isLoaded: Boolean(query.data),
    isError: query.isError,
    refetch: query.refetch,
  };
}
