import { isSameMonth } from "date-fns";

import EmptyState from "@/components/shared/EmptyState";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// One bar split in two parts, with the number of each part under it
function SplitBar({ label, parts }) {
  return (
    <div>
      <p className="text-sm text-muted-foreground">{label}</p>
      <div className="mt-2 flex h-3 gap-0.5" role="img" aria-label={`${label}: ${parts.map((part) => `${part.name} ${part.count}`).join(", ")}.`}>
        {parts
          .filter((part) => part.count > 0)
          .map((part) => (
            <span
              key={part.name}
              title={`${part.name}: ${part.count}`}
              className="min-w-1 rounded-sm"
              style={{ flexGrow: part.count, backgroundColor: part.color }}
            />
          ))}
      </div>
      <ul className="mt-2 grid grid-cols-2 gap-x-4 text-sm">
        {parts.map((part) => (
          <li key={part.name} className="flex items-center gap-2">
            <span aria-hidden="true" className="size-2 shrink-0 rounded-full" style={{ backgroundColor: part.color }} />
            <span className="min-w-0 flex-1 truncate text-muted-foreground">{part.name}</span>
            <span className="tabular-nums">{part.count}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Chip text for a total stat, or nothing when no items were added this month. */
function newThisMonthLabel(items) {
  const now = new Date();
  const count = items.filter((item) => isSameMonth(new Date(item.created_at), now)).length;
  return count > 0 ? `+${count} new` : undefined;
}

// Chart: how many projects there are, how many are active, and how many are for a client
export default function ProjectsChart({ projects }) {
  const activeCount = projects.filter((project) => project.is_active).length;
  const clientCount = projects.filter((project) => project.project_for).length;
  const newLabel = newThisMonthLabel(projects);

  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <h2 className="text-xl">Projects</h2>
      {projects.length === 0 ? (
        <EmptyState bare className="py-6" image="icon-empty-projects" title="No projects yet" description="Projects you create are counted here." />
      ) : (
        <>
          <p className="mt-2 flex items-baseline gap-2">
            <span className="text-3xl leading-none tabular-nums">{projects.length}</span>
            <span className="text-sm text-muted-foreground">in total{newLabel && `, ${newLabel} this month`}</span>
          </p>
          <div className="mt-5 grid gap-5">
            <SplitBar
              label="Status"
              parts={[
                { name: "Active", count: activeCount, color: "var(--success)" },
                { name: "Inactive", count: projects.length - activeCount, color: "var(--chart-4)" },
              ]}
            />
            <SplitBar
              label="Made for"
              parts={[
                { name: "Clients", count: clientCount, color: "var(--chart-1)" },
                { name: "Myself", count: projects.length - clientCount, color: "var(--chart-4)" },
              ]}
            />
          </div>
        </>
      )}
    </FadeIn>
  );
}
