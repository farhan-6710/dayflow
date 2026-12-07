import { ShellSidebarContent } from "@/shared/components/ShellSidebarContent";
import { cn } from "@/shared/lib/utils";
import type { ShellSidebarConfig } from "@/shared/types/components";

export type ShellSidebarProps = {
  config: ShellSidebarConfig;
  collapsed: boolean;
  onToggleSidebar?: () => void;
};

export function ShellSidebar({ config, collapsed, onToggleSidebar }: ShellSidebarProps) {
  return (
    <aside
      className={cn(
        "hidden shrink-0 border-r border-sidebar-border bg-sidebar text-sidebar-foreground transition-[width] duration-600 ease-[cubic-bezier(0.32,0.72,0,1)] lg:block",
        collapsed ? "w-[4.5rem]" : "w-64",
      )}
    >
      <ShellSidebarContent
        config={config}
        collapsed={collapsed}
        onToggleSidebar={onToggleSidebar}
      />
    </aside>
  );
}
