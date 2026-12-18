import { m } from "framer-motion";
import { ArrowRight, Lock } from "lucide-react";

import AccessTilePane from "@/components/site/faux/bento/AccessTilePane";
import FauxBar from "@/components/site/faux/FauxBar";
import FauxPill from "@/components/site/faux/FauxPill";
import { FAUX_EASE } from "@/constants/site/fauxMotion";
import { useFauxTimeline } from "@/hooks/site/useFauxTimeline";

/** Beats: your projects, then the client's portal resolves to only what is shared with them. */
const HOLDS = [700] as const;

const ROW_STAGGER = 0.12;

const PROJECTS = [
  { name: "Atlas rebrand", owner: "Atlas Coffee", shared: true },
  { name: "Orbit launch", owner: "Orbit", shared: false },
  { name: "Portfolio", owner: "Personal", shared: false },
] as const;

const LOCKED_WIDTHS = ["58%", "44%"];

/**
 * Row-level security as a diagram: every project in your workspace on the left, and the same list as the
 * Atlas Coffee portal sees it on the right, where only the shared project shows and the rest stay locked.
 */
export default function AccessTile() {
  const { ref, step } = useFauxTimeline(HOLDS);
  const resolved = step >= 1;

  return (
    <div ref={ref} aria-hidden="true" className="absolute inset-0 grid grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)] items-start gap-3 px-6 pt-1">
      <AccessTilePane title="Your workspace">
        {PROJECTS.map((project) => (
          <div key={project.name} className="flex items-center gap-2 rounded-md bg-background px-2.5 py-2">
            <span className="truncate text-[13px] text-foreground">{project.name}</span>
            <FauxPill className="ml-auto hidden sm:inline-flex">{project.owner}</FauxPill>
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
                transition={{ duration: 0.55, ease: FAUX_EASE, delay }}
                className="flex items-center gap-2 rounded-md bg-background px-2.5 py-2"
              >
                <span className="truncate text-[13px] text-foreground">{project.name}</span>
                <FauxPill tone="success" className="ml-auto">Shared</FauxPill>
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
              <FauxBar width={width} />
            </m.div>
          );
        })}
      </AccessTilePane>
    </div>
  );
}
