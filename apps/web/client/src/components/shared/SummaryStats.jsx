import { StatArt } from "@/components/shared/Art";
import IconTile from "@/components/shared/IconTile";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// tone and art: the icon's colour and the shape behind the number, see IconTile and StatArt
/** The compact stat row at the top of list and detail pages. */
export default function SummaryStats({ items, isLoading = false }) {
  return (
    <Phantom loading={isLoading}>
      <div className="grid min-w-0 grid-cols-2 gap-3 sm:gap-4 xl:grid-cols-4">
        {items.map(({ id, label, value, icon, tone, art, trend }) => (
          <Reveal key={id} className={cn(panelClassName, "flex min-w-0 items-center gap-3 p-3 sm:p-4")}>
            <StatArt name={art} tone={tone} />
            <IconTile icon={icon} tone={tone} className="hidden size-11 sm:flex" />
            <div className="flex flex-col gap-1 min-w-0 flex-1">
              <p className="truncate text-sm text-muted-foreground">{label}</p>
              <p className="min-w-10 text-2xl leading-tight tabular-nums">{value}</p>
            </div>
            {trend && (
              <span className="shrink-0 self-end rounded-full bg-success/15 px-2 py-0.5 text-xs text-success-text">{trend}</span>
            )}
          </Reveal>
        ))}
      </div>
    </Phantom>
  );
}
