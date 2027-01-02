import { useEffect, useState } from "react";
import { BellRing, CheckCircle2, Flag, NotebookPen } from "lucide-react";
import { animate, m } from "framer-motion";

import PreviewAvatar from "@/components/site/previews/PreviewAvatar";
import PreviewTextLine from "@/components/site/previews/PreviewTextLine";
import PreviewBadge from "@/components/site/previews/PreviewBadge";
import { PREVIEW_EASE } from "@/constants/site/previewMotion";

const DONE_THIS_WEEK = 12;

function FloatingCardIcon({ children }) {
  return <span className="flex size-8 flex-none items-center justify-center rounded-lg bg-chart-1/12 text-chart-1">{children}</span>;
}

/** Whole numbers counting up to `to` once `run` turns on. */
function CountUpNumber({ to, run }) {
  const [value, setValue] = useState(run ? to : 0);
  useEffect(() => {
    if (!run) return;
    const controls = animate(0, to, { duration: 1.1, ease: PREVIEW_EASE, onUpdate: (latest) => setValue(Math.round(latest)) });
    return () => controls.stop();
  }, [run, to]);
  return <span className="tabular-nums">{value}</span>;
}

function TypingDots() {
  return (
    <span className="flex items-center gap-1 py-1">
      {[0, 1, 2].map((dot) => (
        <m.span
          key={dot}
          className="size-1.5 rounded-full bg-muted-foreground/60"
          animate={{ opacity: [0.3, 1, 0.3] }}
          transition={{ duration: 1, repeat: Infinity, delay: dot * 0.15 }}
        />
      ))}
    </span>
  );
}

/** What each feature chapter's floating card shows; `step` advances its small animation. */
export default function FeatureFloatingCardContent({ slug, step }) {
  const settled = step >= 2;
  switch (slug) {
    case "insights":
      return (
        <div className="flex items-center gap-3">
          <FloatingCardIcon><CheckCircle2 className="size-4" /></FloatingCardIcon>
          <div>
            <div className="font-heading text-2xl leading-none text-foreground"><CountUpNumber to={DONE_THIS_WEEK} run={step >= 1} /></div>
            <div className="mt-1 text-xs text-muted-foreground">Tasks done this week</div>
          </div>
        </div>
      );
    case "clients":
      return (
        <div className="flex items-start gap-2.5">
          <PreviewAvatar initials="DK" tone="green" />
          <div className="min-w-0">
            <div className="text-xs text-muted-foreground">Daniel · Harbor Labs</div>
            <div className="mt-1 rounded-lg rounded-tl-sm bg-background px-3 py-2 text-[13px] leading-[1.35] text-foreground">
              {settled ? "Can we move the review to Thursday?" : <TypingDots />}
            </div>
          </div>
        </div>
      );
    case "projects":
      return (
        <div className="flex items-start gap-3">
          <FloatingCardIcon><NotebookPen className="size-4" /></FloatingCardIcon>
          <div className="min-w-0 flex-1">
            <div className="flex items-center gap-2">
              <span className="truncate font-serif text-[13px] text-foreground">Launch checklist</span>
              <PreviewBadge className="ml-auto">Planning</PreviewBadge>
            </div>
            <div className="mt-2 grid gap-1.5">
              <PreviewTextLine width="90%" />
              <PreviewTextLine width="64%" />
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
          <PreviewBadge tone="accent" className="ml-auto gap-1"><Flag className="size-3" />High</PreviewBadge>
        </div>
      );
    default:
      return (
        <div className="flex items-center gap-3">
          <FloatingCardIcon><BellRing className="size-4" /></FloatingCardIcon>
          <div className="min-w-0">
            <div className="truncate text-[13px] text-foreground">Send weekly report</div>
            <div className="mt-0.5 text-xs text-muted-foreground tabular-nums">5:00 PM · Mon, Wed, Fri</div>
          </div>
        </div>
      );
  }
}
