import type { LucideIcon } from "lucide-react";

export type FloatingIconName =
  | "calendar"
  | "clock"
  | "folder"
  | "notebook"
  | "bell"
  | "users"
  | "list"
  | "messages"
  | "chart"
  | "sparkles";

export type FloatingIconItem = {
  icon: FloatingIconName;
  className: string;
  rotate: number;
  delay?: number;
};

export type SiteScreenId = "dashboard" | "clients" | "projects" | "calendar" | "reminders";

/** One workspace page captured for the site, in both themes. */
export type SiteScreen = { id: SiteScreenId; label: string; alt: string; light: string; dark: string };

export type FeatureChapterItem = {
  slug: string;
  title: string;
  /** Which workspace capture (see `siteScreens.ts`) illustrates this chapter. */
  screen: SiteScreenId;
  summary: string;
  benefits: string[];
};

export type SpotlightStat = { value: string; label: string };

export type ProcessStep = { num: string; icon: LucideIcon; title: string; text: string };

export type FaqItem = { q: string; a: string };

export type UseCase = { role: string; focus: string; text: string };

export type ContactCard = {
  icon: LucideIcon;
  title: string;
  text: string;
  label: string;
  href: string;
  external?: boolean;
};
