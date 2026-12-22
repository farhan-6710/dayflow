import PanelHeading from "@/components/shared/PanelHeading";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

/** Label and value rows in a details card. */
export default function DetailsPanel({ icon, title, rows }) {
  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading icon={icon} title={title} />
      <dl className="mt-2 text-sm">
        {rows.map(({ icon: RowIcon, label, value }) => (
          <div key={label} className="flex items-center gap-3 border-b border-border py-2.5 last:border-b-0">
            <dt className="flex w-28 shrink-0 items-center gap-2 text-muted-foreground">
              <RowIcon className="size-4 shrink-0" aria-hidden="true" />
              {label}
            </dt>
            <dd className="min-w-0 break-words">{value}</dd>
          </div>
        ))}
      </dl>
    </FadeIn>
  );
}
