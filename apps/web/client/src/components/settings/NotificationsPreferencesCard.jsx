import { Bell } from "lucide-react";

import SettingsCard from "@/components/settings/SettingsCard";
import SettingToggleRow from "@/components/settings/SettingToggleRow";
import { NOTIFICATION_SETTING_KEYS } from "@/constants/settings/userSettings";

// The notification switches on the settings page
export default function NotificationsPreferencesCard() {
  return (
    <SettingsCard title="Notifications" description="Saved to your account." icon={Bell}>
      <div className="divide-y divide-border">
        {NOTIFICATION_SETTING_KEYS.map((key) => (
          <SettingToggleRow key={key} settingKey={key} />
        ))}
      </div>
    </SettingsCard>
  );
}
