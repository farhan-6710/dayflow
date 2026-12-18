import Phantom from "@/components/shared/Phantom";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

type ChartSkeletonProps = {
  title: string;
  /** The real chart's height, so nothing moves when it loads. */
  chartClassName: string;
};

/* Lists */

/** A chart panel while its data loads. The empty box measures as one block the chart's size. */
export default function ChartSkeleton({ title, chartClassName }: ChartSkeletonProps) {
  return (
    <Phantom>
      <section className={cn(panelClassName, "min-w-0 p-5")}>
        <h2 className="text-xl">{title}</h2>
        <div className={cn("mt-3 rounded-lg", chartClassName)} />
      </section>
    </Phantom>
  );
}
