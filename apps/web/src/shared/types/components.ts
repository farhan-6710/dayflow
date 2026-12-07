import type { LucideIcon } from "lucide-react";
import type { KeyboardEvent, ReactNode } from "react";
import type { DateRange } from "react-day-picker";

import type { DayflowImageName } from "@/shared/constants/dayflowImages";
import type { DateFilterPeriodId } from "@/shared/constants/dateFilters";
import type { Client, Project } from "@/shared/types/types";
import type { ShellNavIconKey } from "@/shared/constants/shellNavIcons";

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

export type StatCardItem = {
  id: string;
  label: string;
  value: ReactNode;
  description?: string;
  delta?: string;
  deltaLabel?: string;
  trend?: "positive" | "negative";
  href?: string;
  icon: LucideIcon;
};

export type DirectoryTableColumn = {
  label: string;
  align?: "left" | "center" | "right";
  className?: string;
  /** Makes the header a sort button. */
  onSort?: () => void;
  sortDirection?: "asc" | "desc" | null;
};

export type DateFiltersFilterState =
  | { mode: "all" }
  | { mode: "period"; period: DateFilterPeriodId }
  | { mode: "range"; from: Date; to: Date };

export type DateFiltersProps = {
  activeQuickPeriod: DateFilterPeriodId | null;
  isDateRangeActive: boolean;
  periodLabel: string;
  rangeButtonLabel: string;
  pickerRange: DateRange | undefined;
  isPickerOpen: boolean;
  pickerError: string | null;
  onToggleQuickPeriod: (period: DateFilterPeriodId) => void;
  onClearFilters: () => void;
  onClearDateRange: () => void;
  onApplyDateRange: () => void;
  onPickerRangeChange: (range: DateRange | undefined) => void;
  onPickerOpenChange: (open: boolean) => void;
  onPickerKeyDown: (event: KeyboardEvent) => void;
};

export type ProjectFormDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** Null creates a new project. */
  project: Project | null;
  clients: Client[];
  /** Client id to prefill when creating. */
  defaultProjectFor?: string | null;
  lockProjectFor?: boolean;
  onSaved: (project: Project) => void;
  /** Edit only: opens the delete confirmation flow. */
  onDelete?: (project: Project) => void;
};

export type BreadcrumbItem = { label: string; to?: string };
