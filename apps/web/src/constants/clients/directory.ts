export const CLIENTS_GRID_CLASS = "md:grid-cols-[1.3fr_1fr_1.5fr_6rem_3.5rem]";

export const CLIENT_SORT_COLUMNS = [
  { key: "company_name", label: "Company" },
  { key: "client_name", label: "Contact" },
  { key: "email", label: "Email" },
] as const;

export type ClientSortKey = (typeof CLIENT_SORT_COLUMNS)[number]["key"];

export const PORTAL_STATUS_LABELS = {
  off: "Off",
  waiting: "Waiting for first sign-in",
  connected: "Connected",
};

export const CLIENT_PORTAL_FILTERS = [
  { value: "all", label: "All portal access" },
  { value: "off", label: PORTAL_STATUS_LABELS.off },
  { value: "waiting", label: PORTAL_STATUS_LABELS.waiting },
  { value: "connected", label: PORTAL_STATUS_LABELS.connected },
];
