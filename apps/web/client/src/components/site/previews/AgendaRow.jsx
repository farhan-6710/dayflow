import PreviewCheckbox from "@/components/site/previews/PreviewCheckbox";
import PreviewBadge from "@/components/site/previews/PreviewBadge";
import { cn } from "@/lib/utils";

export default function AgendaRow({ time, title, icon: Icon, done = false, isTask = false, badge }) {
  return (
    <div className="grid grid-cols-[4.25rem_minmax(0,1fr)] items-center gap-3 border-t border-border/70 px-4 py-2.5">
      <span className="text-xs text-muted-foreground tabular-nums">{time}</span>
      <div className="flex min-w-0 items-center gap-2.5">
        {isTask ? <PreviewCheckbox done={done} /> : <Icon className="size-4 flex-none text-muted-foreground" aria-hidden="true" />}
        <span className={cn("truncate text-sm transition-colors duration-300", done ? "text-muted-foreground line-through" : "text-foreground")}>
          {title}
        </span>
        {badge && <PreviewBadge tone="accent" className="ml-auto">{badge}</PreviewBadge>}
      </div>
    </div>
  );
}
