import { Link } from "react-router";

import { StatArt } from "@/components/shared/Art";
import IconTile from "@/components/shared/IconTile";
import Reveal from "@/components/shared/Reveal";
import StatCardTrend from "@/components/shared/StatCardTrend";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// card.tone: the icon's colour, see IconTile. card.art: the shape behind the number, see StatArt
/** Label and icon on top, then the value with its caption on one row, then the trend. */
export default function StatCard({ card }) {
  return (
    <Reveal className="h-full min-w-0">
      <article
        className={cn(
          panelClassName,
          "relative flex h-full min-w-0 flex-col p-3 sm:p-4",
          card.href && "transition-transform duration-200 hover:-translate-y-0.5",
        )}
      >
        <StatArt name={card.art} tone={card.tone} />
        <div className="flex items-start justify-between gap-2">
          <h2 className="min-w-0 font-sans text-sm leading-tight text-muted-foreground sm:pt-1">
            {card.href ? (
              <Link
                to={card.href}
                className="outline-none after:absolute after:inset-0 after:rounded-xl focus-visible:after:ring-[3px] focus-visible:after:ring-ring/50"
              >
                {card.label}
              </Link>
            ) : (
              card.label
            )}
          </h2>
          <IconTile icon={card.icon} tone={card.tone} className="size-9" />
        </div>
        <div className="mt-2 flex min-w-0 items-baseline gap-2">
          <p className="min-w-14 shrink-0 sm:min-w-0 text-2xl leading-none tabular-nums sm:text-3xl">{card.value}</p>
          {card.description && (
            <p className="min-w-0 text-xs leading-snug text-muted-foreground text-pretty">{card.description}</p>
          )}
        </div>
        {card.delta && (
          <div className="mt-2">
            <StatCardTrend delta={card.delta} deltaLabel={card.deltaLabel} trend={card.trend} />
          </div>
        )}
      </article>
    </Reveal>
  );
}
