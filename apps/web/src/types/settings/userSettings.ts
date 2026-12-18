/** On/off preferences, stored on the user's profile. */
export type UserSettings = {
  page_transitions: boolean;
  in_app_reminders: boolean;
  email_updates: boolean;
  desktop_alerts: boolean;
  weekly_digest: boolean;
};

export type UserSettingKey = keyof UserSettings;
