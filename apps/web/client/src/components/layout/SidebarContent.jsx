import { useId } from "react";
import { Link } from "react-router";
import { PanelLeftClose, PanelRightClose } from "lucide-react";

import DayFlowLogo from "@/components/shared/DayFlowLogo";
import FadeIn from "@/components/shared/FadeIn";
import SidebarLink from "@/components/layout/SidebarLink";
import SidebarQuickAction from "@/components/layout/SidebarQuickAction";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";

// Logo, page links and quick action, shared by the sidebar and the mobile sheet
export default function SidebarContent({
  config,
  collapsed,
  onNavigate,
  onToggleSidebar,
}) {
  const markId = useId();

  return (
    <div className="flex h-full min-h-0 flex-col">
      <FadeIn kind="sidebar" className="shrink-0 border-b border-border">
        <div
          className={cn("flex h-[63px] items-center justify-center", !collapsed && "px-3")}
        >
          {collapsed ? (
            <button
              type="button"
              onClick={onToggleSidebar}
              aria-label={`Expand ${BRAND_NAME} sidebar`}
              className="flex size-10 items-center justify-center rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-sidebar-ring/50"
            >
              <DayFlowLogo className="size-10" />
            </button>
          ) : (
            <Link
              to={config.homeLink}
              onClick={onNavigate}
              aria-label={`${BRAND_NAME} home`}
              className="flex min-w-0 items-center gap-1 rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-sidebar-ring/50"
            >
              <DayFlowLogo className="size-10" />
              <span className="min-w-0 leading-none">
                <span className="block truncate text-xl">{BRAND_NAME}</span>
                <span className="-mt-1 block truncate text-[11px] text-sidebar-foreground/70">
                  {config.brandSubtitle}
                </span>
              </span>
            </Link>
          )}
        </div>
      </FadeIn>

      <nav
        aria-label="Main"
        className="min-h-0 flex-1 overflow-y-auto px-3 py-2"
      >
        <ul className="grid gap-0.5">
          {config.nav.map((item) => (
            <FadeIn as="li" kind="sidebar" key={item.to}>
              <SidebarLink
                item={item}
                collapsed={collapsed}
                onNavigate={onNavigate}
                markId={markId}
              />
            </FadeIn>
          ))}
        </ul>
      </nav>

      <FadeIn
        kind="sidebar"
        className="shrink-0 space-y-3 border-t border-border p-3"
      >
        {!collapsed && (
          <SidebarQuickAction
            action={config.quickAction}
            onNavigate={onNavigate}
          />
        )}
        {onToggleSidebar && (
          <Button
            type="button"
            variant="outline"
            className={`h-10 w-full gap-3 px-3 ${collapsed ? "justify-center" : "justify-start"}`}
            aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            aria-expanded={!collapsed}
            onClick={onToggleSidebar}
          >
            {collapsed ? (
              <PanelRightClose className="size-4" aria-hidden="true" />
            ) : (
              <PanelLeftClose className="size-4" aria-hidden="true" />
            )}
            {!collapsed && <p>Collapse sidebar</p>}
          </Button>
        )}
      </FadeIn>
    </div>
  );
}
