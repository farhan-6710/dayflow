import { PanelHeading } from "@/shared/components/PanelHeading";
import { Reveal } from "@/shared/components/Reveal";
import { panelClassName } from "@/shared/constants/layoutStyles";
import { cn } from "@/shared/lib/utils";
import type { ReactNode } from "react";
import type { LucideIcon } from "lucide-react";

type DetailsPanelProps = {
  icon: LucideIcon;
  title: string;
  rows: { icon: LucideIcon; label: string; value: ReactNode }[];
  /** `list`: value beside its label, for a narrow rail. `split`: label at the left edge, value at the right, for a wide card. */
  layout?: "list" | "split";
};

/** Label and value rows in a details card. */
export function DetailsPanel({ icon, title, rows, layout = "list" }: DetailsPanelProps) {
  const isSplit = layout === "split";

  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading icon={icon} title={title} />
      <dl className="mt-2 text-sm">
        {rows.map(({ icon: RowIcon, label, value }) => (
          <div key={label} className="flex items-center gap-3 border-b border-border py-2.5 last:border-b-0">
            <dt className={cn("flex shrink-0 items-center gap-2 text-muted-foreground", !isSplit && "w-28")}>
              <RowIcon className="size-4 shrink-0" aria-hidden="true" />
              {label}
            </dt>
            <dd className={cn("min-w-0 break-words", isSplit && "ml-auto flex justify-end text-right")}>{value}</dd>
          </div>
        ))}
      </dl>
    </Reveal>
  );
}
