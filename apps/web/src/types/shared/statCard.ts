import type { LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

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
