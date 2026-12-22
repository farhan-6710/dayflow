import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

/** A chart panel while its data loads. The empty box measures as one block the chart's size. */
// chartClassName: the real chart's height, so nothing moves when it loads.
export default function ChartSkeleton({ title, chartClassName }) {
  return (
    <LoadingSkeleton>
      <section className={cn(panelClassName, "min-w-0 p-5")}>
        <h2 className="text-xl">{title}</h2>
        <div className={cn("mt-3 rounded-lg", chartClassName)} />
      </section>
    </LoadingSkeleton>
  );
}
