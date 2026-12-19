import { Bell } from "lucide-react";

import SettingsCard from "@/components/settings/SettingsCard";
import UserSettingToggleRow from "@/components/settings/UserSettingToggleRow";
import { NOTIFICATION_SETTING_KEYS } from "@/constants/settings/userSettings";

// The notification switches on the settings page
export default function NotificationsPreferencesCard() {
  return (
    <SettingsCard title="Notifications" description="Saved to your account." icon={Bell} art="reminders">
      <div className="divide-y divide-border">
        {NOTIFICATION_SETTING_KEYS.map((key) => (
          <UserSettingToggleRow key={key} settingKey={key} />
        ))}
      </div>
    </SettingsCard>
  );
}
