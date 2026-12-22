export const PORTAL_STATUS_LABELS = {
  off: "Off",
  waiting: "Waiting for first sign-in",
  connected: "Connected",
};

export const CLIENT_PORTAL_FILTERS = [
  { value: "all", label: "All access" },
  { value: "off", label: "Portal off" },
  { value: "waiting", label: "Waiting" },
  { value: "connected", label: PORTAL_STATUS_LABELS.connected },
];
