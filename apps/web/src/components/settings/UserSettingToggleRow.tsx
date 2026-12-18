import { useMutation, useQueryClient } from "@tanstack/react-query";

import PreferenceToggleRow from "@/components/settings/PreferenceToggleRow";
import { USER_SETTING_COPY } from "@/constants/settings/userSettings";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUserSettings } from "@/hooks/settings/useUserSettings";
import { saveUserSettings } from "@/services/settings/userSettingsService";
import type { UserSettingKey, UserSettings } from "@/types/settings/userSettings";
import { writeSavedSettings } from "@/utils/settings/savedSettings";
import { showToast } from "@/utils/shared/showToast";

// One on/off setting, saved to the account
export default function UserSettingToggleRow({ settingKey }: { settingKey: UserSettingKey }) {
  const userId = useAuth().user?.id ?? "";
  const queryClient = useQueryClient();
  const { settings } = useUserSettings();
  const { label, description, onDetail, offDetail } = USER_SETTING_COPY[settingKey];

  // Show the new value everywhere at once
  const changeShown = (value: boolean) =>
    queryClient.setQueryData<UserSettings>(QUERY_KEYS.USER_SETTINGS(userId), (current) => ({
      ...(current ?? settings),
      [settingKey]: value,
    }));

  // Save what is shown now, so two quick changes are both kept. If it fails, switch only this one back
  const saveMutation = useMutation({
    mutationFn: (value: boolean) => saveUserSettings(userId, changeShown(value) ?? settings),
    onSuccess: (saved, value) => {
      writeSavedSettings(saved);
      showToast("success", `${label} turned ${value ? "on" : "off"}`, { description: value ? onDetail : offDetail });
    },
    onError: (_error, value) => {
      changeShown(!value);
      showToast("error", `Couldn't update ${label.toLowerCase()}`, {
        description: "Your change wasn't saved. Check your connection and try again.",
      });
    },
  });

  return (
    <PreferenceToggleRow
      id={`setting-${settingKey}`}
      title={label}
      description={description}
      checked={settings[settingKey]}
      disabled={saveMutation.isPending}
      onCheckedChange={(value) => saveMutation.mutate(value)}
    />
  );
}
