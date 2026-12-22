import SidebarContent from "@/components/layout/SidebarContent";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The sidebar on wide screens, a card beside the page
export default function Sidebar({ config, collapsed, onToggleSidebar }) {
  return (
    <aside
      className={cn(
        panelClassName,
        "my-4 ml-4 hidden shrink-0 overflow-hidden transition-[width] duration-600 ease-[cubic-bezier(0.32,0.72,0,1)] lg:block",
        collapsed ? "w-[4.5rem]" : "w-64",
      )}
    >
      <SidebarContent
        config={config}
        collapsed={collapsed}
        onToggleSidebar={onToggleSidebar}
      />
    </aside>
  );
}
