import { useMutation, useQueryClient } from "@tanstack/react-query";

import { Switch } from "@/components/ui/switch";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUserSettings } from "@/hooks/settings/useUserSettings";
import { updateUserSettings } from "@/services/settings/userSettingsService";
import { writeSavedSettings } from "@/utils/settings/savedSettings";
import { showToast } from "@/utils/shared/showToast";

// The Page transitions switch, saved to the account
export default function PageTransitionsRow() {
  const queryClient = useQueryClient();
  const { settings, isLoaded } = useUserSettings();

  // Show the new value at once. If saving fails, switch it back
  const changeShown = (isOn) => queryClient.setQueryData(QUERY_KEYS.USER_SETTINGS, { page_transitions: isOn });
  const saveMutation = useMutation({
    mutationFn: (isOn) => updateUserSettings({ page_transitions: isOn }),
    onMutate: changeShown,
    onSuccess: (saved, isOn) => {
      writeSavedSettings(saved);
      showToast("success", `Page transitions turned ${isOn ? "on" : "off"}`, {
        description: isOn
          ? "The shutter animation now plays between pages."
          : "Pages now open at once, without the shutter animation.",
      });
    },
    onError: (error, isOn) => {
      changeShown(!isOn);
      showToast("error", error.message);
    },
  });

  return (
    <div className="flex items-start justify-between gap-4 pt-3">
      <div className="min-w-0">
        <label htmlFor="settings-page-transitions" className="text-sm font-medium">
          Page transitions
        </label>
        <p className="mt-0.5 text-sm text-pretty text-muted-foreground">
          Play the shutter animation between pages. It always plays once when {BRAND_NAME} opens.
        </p>
      </div>
      <Switch
        id="settings-page-transitions"
        className="relative mt-0.5 shrink-0 after:absolute after:-inset-3"
        checked={settings.page_transitions}
        disabled={!isLoaded || saveMutation.isPending}
        onCheckedChange={(isOn) => saveMutation.mutate(isOn)}
      />
    </div>
  );
}
