// A copy of the settings in this browser, so the first page can follow them before they load

/** Matches the column defaults in the database. Used until the saved settings load. */
const DEFAULT_USER_SETTINGS = { page_transitions: false };

/**
 * Last settings loaded from the database, mirrored per browser so the first page
 * can respect them before the request returns.
 */
const USER_SETTINGS_MIRROR_KEY = "dayflow.user-settings";

// The settings last used in this browser
export function readSavedSettings() {
  try {
    const saved = localStorage.getItem(USER_SETTINGS_MIRROR_KEY);
    return saved ? { ...DEFAULT_USER_SETTINGS, ...(JSON.parse(saved)) } : DEFAULT_USER_SETTINGS;
  } catch {
    // Storage blocked or unreadable: use the defaults
    return DEFAULT_USER_SETTINGS;
  }
}

// Remember the settings in this browser
export function writeSavedSettings(settings) {
  try {
    localStorage.setItem(USER_SETTINGS_MIRROR_KEY, JSON.stringify(settings));
  } catch {
    // Storage blocked: the database still holds the choice
  }
}
