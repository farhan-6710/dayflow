/** Matches the column defaults in the database. Used until the saved settings load. */
export const DEFAULT_USER_SETTINGS = { page_transitions: false };

/**
 * Last settings loaded from the database, mirrored per browser so the first page
 * can respect them before the request returns.
 */
export const USER_SETTINGS_MIRROR_KEY = "dayflow.user-settings";
