import { NavLink, useMatch } from "react-router";

import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { shellNavIcons } from "@/constants/layout/shellNavIcons";
import { cn } from "@/lib/utils";
import type { ShellNavItem } from "@/types/layout/shell";

type ShellNavLinkProps = {
  item: ShellNavItem;
  collapsed: boolean;
  onNavigate?: () => void;
};

export default function ShellNavLink({ item, collapsed, onNavigate }: ShellNavLinkProps) {
  const Icon = shellNavIcons[item.icon];
  // A plain string class: Tooltip's Slot would stringify NavLink's className function.
  const isActive = Boolean(useMatch({ path: item.to, end: false }));

  const link = (
    <NavLink
      to={item.to}
      onClick={onNavigate}
      aria-label={collapsed ? item.label : undefined}
      className={cn(
        "flex h-10 items-center gap-3 rounded-lg text-sm transition-colors outline-none focus-visible:ring-[3px] focus-visible:ring-sidebar-ring/50",
        collapsed ? "justify-center" : "px-3",
        isActive
          ? "bg-sidebar-primary text-sidebar-primary-foreground"
          : "text-sidebar-foreground hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
      )}
    >
      <Icon className="size-[1.125rem] shrink-0" aria-hidden="true" />
      {!collapsed && <span className="truncate">{item.label}</span>}
    </NavLink>
  );

  if (!collapsed) {
    return link;
  }

  return (
    <Tooltip>
      <TooltipTrigger asChild>{link}</TooltipTrigger>
      <TooltipContent side="right">{item.label}</TooltipContent>
    </Tooltip>
  );
}
