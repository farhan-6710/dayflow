import { BellRing, CheckCircle2, Flag, NotebookPen } from "lucide-react";

import FauxAvatar from "@/components/site/faux/FauxAvatar";
import FauxBar from "@/components/site/faux/FauxBar";
import FauxPill from "@/components/site/faux/FauxPill";
import SatelliteCountUp from "@/components/site/faux/SatelliteCountUp";
import SatelliteIconTile from "@/components/site/faux/SatelliteIconTile";
import SatelliteTypingDots from "@/components/site/faux/SatelliteTypingDots";

const DONE_THIS_WEEK = 12;

/** What each feature chapter's satellite card shows; `step` advances its small animation. */
export default function FeatureSatelliteBody({ slug, step }: { slug: string; step: number }) {
  const settled = step >= 2;
  switch (slug) {
    case "insights":
      return (
        <div className="flex items-center gap-3">
          <SatelliteIconTile><CheckCircle2 className="size-4" /></SatelliteIconTile>
          <div>
            <div className="font-heading text-2xl leading-none text-foreground"><SatelliteCountUp to={DONE_THIS_WEEK} run={step >= 1} /></div>
            <div className="mt-1 text-xs text-muted-foreground">Tasks done this week</div>
          </div>
        </div>
      );
    case "clients":
      return (
        <div className="flex items-start gap-2.5">
          <FauxAvatar initials="DK" tone="green" />
          <div className="min-w-0">
            <div className="text-xs text-muted-foreground">Daniel · Harbor Labs</div>
            <div className="mt-1 rounded-lg rounded-tl-sm bg-background px-3 py-2 text-[13px] leading-[1.35] text-foreground">
              {settled ? "Can we move the review to Thursday?" : <SatelliteTypingDots />}
            </div>
          </div>
        </div>
      );
    case "projects":
      return (
        <div className="flex items-start gap-3">
          <SatelliteIconTile><NotebookPen className="size-4" /></SatelliteIconTile>
          <div className="min-w-0 flex-1">
            <div className="flex items-center gap-2">
              <span className="truncate font-serif text-[13px] text-foreground">Launch checklist</span>
              <FauxPill className="ml-auto">Planning</FauxPill>
            </div>
            <div className="mt-2 grid gap-1.5">
              <FauxBar width="90%" />
              <FauxBar width="64%" />
            </div>
          </div>
        </div>
      );
    case "calendar":
      return (
        <div className="flex items-center gap-3">
          <span className="h-9 w-1 flex-none rounded-full bg-chart-1" />
          <div className="min-w-0">
            <div className="truncate text-[13px] text-foreground">Wireframe review</div>
            <div className="mt-0.5 text-xs text-muted-foreground tabular-nums">Wed · 2:00 PM</div>
          </div>
          <FauxPill tone="accent" className="ml-auto gap-1"><Flag className="size-3" />High</FauxPill>
        </div>
      );
    default:
      return (
        <div className="flex items-center gap-3">
          <SatelliteIconTile><BellRing className="size-4" /></SatelliteIconTile>
          <div className="min-w-0">
            <div className="truncate text-[13px] text-foreground">Send weekly report</div>
            <div className="mt-0.5 text-xs text-muted-foreground tabular-nums">5:00 PM · Mon, Wed, Fri</div>
          </div>
        </div>
      );
  }
}
