import { Moon, Palette, Sun } from "lucide-react";

import { useThemeMode } from "@/hooks/layout/useThemeMode";
import SettingsCard from "@/components/settings/SettingsCard";
import UserSettingToggleRow from "@/components/settings/UserSettingToggleRow";
import { Switch } from "@/components/ui/switch";
import { showToast } from "@/utils/shared/showToast";
import { BRAND_NAME } from "@/constants/brand/brandManifest";

// Dark mode and the page transitions switch
export default function ThemeCard() {
  const { isDark, setDarkMode } = useThemeMode();

  const handleChange = (enabled) => {
    setDarkMode(enabled);
    showToast("success", `Dark mode turned ${enabled ? "on" : "off"}`, {
      description: `${BRAND_NAME} now uses the ${enabled ? "dark" : "light"} theme in this browser.`,
    });
  };

  return (
    <SettingsCard
      title="Appearance"
      description="The theme follows your device until you choose, in this browser. Motion is saved to your account."
      icon={Palette}
      art="theme"
    >
      <div className="divide-y divide-border">
        <div className="flex min-h-10 items-center justify-between gap-4 pb-3">
          <label htmlFor="settings-dark-mode" className="text-sm">
            Dark mode
          </label>
          <div className="flex items-center gap-2 text-muted-foreground">
            <Sun className="size-4" aria-hidden="true" />
            <Switch
              id="settings-dark-mode"
              className="relative after:absolute after:-inset-3"
              checked={isDark}
              onCheckedChange={handleChange}
            />
            <Moon className="size-4" aria-hidden="true" />
          </div>
        </div>
        <UserSettingToggleRow settingKey="page_transitions" />
      </div>
    </SettingsCard>
  );
}
