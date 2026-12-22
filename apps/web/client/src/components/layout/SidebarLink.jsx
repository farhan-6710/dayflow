import { NavLink, useMatch } from "react-router";

import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { sidebarIcons } from "@/constants/layout/sidebarIcons";
import { cn } from "@/lib/utils";

// One page link in the sidebar. markId: the same for all links of one sidebar
export default function SidebarLink({ item, collapsed, onNavigate, markId }) {
  const Icon = sidebarIcons[item.icon];
  // A plain string class: Tooltip's Slot would stringify NavLink's className function.
  const isActive = Boolean(useMatch({ path: item.to, end: false }));

  const link = (
    <NavLink
      to={item.to}
      onClick={onNavigate}
      aria-label={collapsed ? item.label : undefined}
      className={cn(
        "relative isolate flex h-10 items-center gap-3 rounded-lg text-sm transition-colors duration-250 outline-none focus-visible:ring-[3px] focus-visible:ring-sidebar-ring/50",
        collapsed ? "justify-center" : "px-3",
        isActive
          ? "text-sidebar-primary-foreground"
          : "text-sidebar-foreground hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
      )}
    >
      {isActive && <SlidingTabIndicator id={markId} radius={16} className="bg-sidebar-primary" />}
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
