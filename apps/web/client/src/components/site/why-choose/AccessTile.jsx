import { m } from "framer-motion";
import { ArrowRight, Lock } from "lucide-react";

import PreviewTextLine from "@/components/site/previews/PreviewTextLine";
import PreviewBadge from "@/components/site/previews/PreviewBadge";
import { PREVIEW_EASE } from "@/constants/site/previewMotion";
import { usePreviewSteps } from "@/hooks/site/usePreviewSteps";
import { cn } from "@/lib/utils";

/** Beats: your projects, then the client's portal resolves to only what is shared with them. */
const HOLDS = [700];

const ROW_STAGGER = 0.12;

const PROJECTS = [
  { name: "Atlas rebrand", owner: "Atlas Coffee", shared: true },
  { name: "Orbit launch", owner: "Orbit", shared: false },
  { name: "Portfolio", owner: "Personal", shared: false },
];

const LOCKED_WIDTHS = ["58%", "44%"];

function AccessTilePane({ title, children, className }) {
  return (
    <div className={cn("min-w-0 rounded-xl border border-border bg-card p-3 shadow-sm", className)}>
      <div className="px-1 pb-2 text-[11px] tracking-wide text-muted-foreground uppercase">{title}</div>
      <div className="grid gap-1">{children}</div>
    </div>
  );
}

/**
 * Row-level security as a diagram: every project in your workspace on the left, and the same list as the
 * Atlas Coffee portal sees it on the right, where only the shared project shows and the rest stay locked.
 */
export default function AccessTile() {
  const { ref, step } = usePreviewSteps(HOLDS);
  const resolved = step >= 1;

  return (
    <div ref={ref} aria-hidden="true" className="absolute inset-0 grid grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)] items-start gap-3 px-6 pt-1">
      <AccessTilePane title="Your workspace">
        {PROJECTS.map((project) => (
          <div key={project.name} className="flex items-center gap-2 rounded-md bg-background px-2.5 py-2">
            <span className="truncate text-[13px] text-foreground">{project.name}</span>
            <PreviewBadge className="ml-auto hidden sm:inline-flex">{project.owner}</PreviewBadge>
          </div>
        ))}
      </AccessTilePane>
      <ArrowRight className="mt-16 size-4 text-muted-foreground" />
      <AccessTilePane title="Atlas Coffee portal">
        {PROJECTS.map((project, index) => {
          const delay = index * ROW_STAGGER;
          if (project.shared) {
            return (
              <m.div
                key={project.name}
                initial={false}
                animate={resolved ? { opacity: 1, x: 0 } : { opacity: 0, x: -12 }}
                transition={{ duration: 0.55, ease: PREVIEW_EASE, delay }}
                className="flex items-center gap-2 rounded-md bg-background px-2.5 py-2"
              >
                <span className="truncate text-[13px] text-foreground">{project.name}</span>
                <PreviewBadge tone="success" className="ml-auto">Shared</PreviewBadge>
              </m.div>
            );
          }
          const width = LOCKED_WIDTHS[index % LOCKED_WIDTHS.length];
          return (
            <m.div
              key={project.name}
              initial={false}
              animate={{ opacity: resolved ? 1 : 0 }}
              transition={{ duration: 0.5, delay }}
              className="flex items-center gap-2.5 rounded-md px-2.5 py-[0.6875rem]"
            >
              <Lock className="size-3.5 flex-none text-muted-foreground/70" />
              <PreviewTextLine width={width} />
            </m.div>
          );
        })}
      </AccessTilePane>
    </div>
  );
}
