import { DEFAULT_USER_SETTINGS, USER_SETTINGS_MIRROR_KEY } from "@/constants/settings/userSettings";
import type { UserSettings } from "@/types/settings/userSettings";

// A copy of the settings in this browser, so the first page can follow them before they load

export function readSavedSettings(): UserSettings {
  try {
    const saved = localStorage.getItem(USER_SETTINGS_MIRROR_KEY);
    return saved ? { ...DEFAULT_USER_SETTINGS, ...(JSON.parse(saved) as Partial<UserSettings>) } : DEFAULT_USER_SETTINGS;
  } catch {
    // Storage blocked or unreadable: use the defaults
    return DEFAULT_USER_SETTINGS;
  }
}

export function writeSavedSettings(settings: UserSettings) {
  try {
    localStorage.setItem(USER_SETTINGS_MIRROR_KEY, JSON.stringify(settings));
  } catch {
    // Storage blocked: the database still holds the choice
  }
}
