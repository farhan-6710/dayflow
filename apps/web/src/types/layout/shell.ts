import type { ShellNavIconKey } from "@/constants/layout/shellNavIcons";
import type { DayflowImageName } from "@/constants/shared/dayflowImages";

export type ShellNavItem = {
  label: string;
  to: string;
  icon: ShellNavIconKey;
};

export type ShellSidebarConfig = {
  homeLink: string;
  brandSubtitle: string;
  nav: ShellNavItem[];
  searchPlaceholder: string;
  /** Account / profile page. */
  profilePath: string;
  settingsPath: string;
  quickAction: {
    image: DayflowImageName;
    title: string;
    description: string;
    buttonLabel: string;
    buttonTo: string;
  };
};

export type BreadcrumbItem = { label: string; to?: string };
