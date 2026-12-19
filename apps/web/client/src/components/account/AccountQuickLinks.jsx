import { CalendarClock, ChartColumn, FolderKanban, LayoutDashboard, Settings } from "lucide-react";
import { Link } from "react-router";

import { CardArt } from "@/components/shared/Art";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

const links = [
  { key: "home", label: "Dashboard", icon: LayoutDashboard },
  { key: "tasks", label: "Tasks", icon: CalendarClock },
  { key: "projects", label: "Projects", icon: FolderKanban },
  { key: "analytics", label: "Analytics", icon: ChartColumn },
  { key: "settings", label: "Settings", icon: Settings },
];

// A page without a path is left out: the client portal has no tasks page
export default function AccountQuickLinks({
  homePath,
  tasksPath,
  projectsPath,
  analyticsPath,
  settingsPath,
}) {
  const hrefs = {
    home: homePath,
    tasks: tasksPath,
    projects: projectsPath,
    analytics: analyticsPath,
    settings: settingsPath,
  };

  return (
    <Reveal as="section" className={cn(panelClassName, "p-5")}>
      <CardArt name="links" />
      <h2 className="text-xl">Quick links</h2>
      <p className="mt-1 text-sm text-muted-foreground">Jump straight to a page.</p>
      <div className="mt-4 grid grid-cols-2 gap-2">
        {links.filter(({ key }) => hrefs[key]).map(({ key, label, icon: Icon }) => (
          <Link
            key={key}
            to={hrefs[key]}
            className="flex items-center gap-2 rounded-xl border border-border bg-background px-3 py-2.5 text-sm transition-colors hover:bg-accent"
          >
            <Icon className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
            {label}
          </Link>
        ))}
      </div>
    </Reveal>
  );
}
