import { Link } from "react-router";

import DayflowImage from "@/components/shared/DayflowImage";
import { Button } from "@/components/ui/button";
import type { ShellSidebarConfig } from "@/types/layout/shell";

type ShellQuickActionProps = {
  action: ShellSidebarConfig["quickAction"];
  onNavigate?: () => void;
};

/** Hidden on short windows so the nav always fits. Title leads; art and CTA follow. */
export default function ShellQuickAction({
  action,
  onNavigate,
}: ShellQuickActionProps) {
  return (
    <section className="rounded-xl border border-sidebar-border bg-sidebar px-3 pt-3 pb-3 text-center text-sidebar-accent-foreground [@media(max-height:760px)]:hidden">
      <p className="text-[11px] font-semibold tracking-[0.14em] text-sidebar-foreground/55 uppercase">
        {action.title}
      </p>
      <DayflowImage
        name={action.image}
        className="mx-auto mt-2.5 h-[4.5rem] w-auto"
      />
      {action.description && (
        <p className="mt-2 text-xs leading-snug text-sidebar-foreground/70 text-pretty">
          {action.description}
        </p>
      )}
      <Button asChild variant="outline" size="sm" className="mt-3 h-9 w-full">
        <Link to={action.buttonTo} onClick={onNavigate}>
          {action.buttonLabel}
        </Link>
      </Button>
    </section>
  );
}
