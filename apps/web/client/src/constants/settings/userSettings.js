import { BRAND_NAME } from "@/constants/brand/brandManifest";

/** Matches the column defaults in the database. Used until the saved settings load. */
export const DEFAULT_USER_SETTINGS = {
  page_transitions: false,
  in_app_reminders: true,
  email_updates: true,
  desktop_alerts: true,
  weekly_digest: false,
};

/**
 * Last settings loaded from the database, mirrored per browser so the first page
 * can respect them before the request returns.
 */
export const USER_SETTINGS_MIRROR_KEY = "dayflow.user-settings";

export const USER_SETTING_COPY = {
  page_transitions: {
    label: "Page transitions",
    description: `Play the shutter animation between pages. It always plays once when ${BRAND_NAME} opens.`,
    onDetail: "The shutter animation now plays between pages.",
    offDetail: "Pages now open at once, without the shutter animation.",
  },
  email_updates: {
    label: "Email updates",
    description: "Receive task emails at your account address.",
    onDetail: "Task emails will go to your account address.",
    offDetail: "You won't get task emails.",
  },
  desktop_alerts: {
    label: "Desktop notifications",
    description: "Allow browser alerts for due tasks in this tab.",
    onDetail: "Due tasks can raise browser alerts.",
    offDetail: "Due tasks won't raise browser alerts.",
  },
  weekly_digest: {
    label: "Weekly digest",
    description: "A Monday summary of open tasks.",
    onDetail: "You'll get a summary every Monday.",
    offDetail: "The Monday summary is off.",
  },
};

export const NOTIFICATION_SETTING_KEYS = [
  "email_updates",
  "desktop_alerts",
  "weekly_digest",
];
