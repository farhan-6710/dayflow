import { useState } from "react";
import { eachMonthOfInterval, format, subMonths } from "date-fns";
import { ChartColumn } from "lucide-react";

import CompletionAreaChart from "@/components/dashboard/CompletionAreaChart";
import OptionDropdown from "@/components/shared/OptionDropdown";
import PanelHeading from "@/components/shared/PanelHeading";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import StatCardTrend from "@/components/shared/StatCardTrend";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { Task } from "@/types/tasks/task";
import { buildCompletionChart } from "@/utils/dashboard/completionChart";

const MONTHS_BACK = 11;
const MONTH_FORMAT = "yyyy-MM";

type TaskCompletionChartProps = {
  isLoading: boolean;
  tasks: Task[];
};

// Completed tasks per day of one month, compared with another month
export default function TaskCompletionChart({ isLoading, tasks }: TaskCompletionChartProps) {
  const now = new Date();

  // The two months shown, such as "2026-12". Starts with this month against the last
  const [primaryMonth, setPrimaryMonth] = useState(format(now, MONTH_FORMAT));
  const [compareMonth, setCompareMonth] = useState(format(subMonths(now, 1), MONTH_FORMAT));

  const chart = buildCompletionChart(tasks, primaryMonth, compareMonth);

  // The last 12 months, newest first
  const monthOptions = eachMonthOfInterval({ start: subMonths(now, MONTHS_BACK), end: now })
    .reverse()
    .map((date) => ({ value: format(date, MONTH_FORMAT), label: format(date, "MMM yyyy") }));

  const growth = chart.growthPercent;
  const growthLabel = growth === null ? null : `${growth > 0 ? "+" : ""}${Math.round(growth)}%`;

  const totals = [
    { dot: "bg-chart-1", value: chart.primaryTotal, label: `Completed (${chart.primaryLabel})` },
    { dot: "bg-chart-3", value: chart.compareTotal, label: `Completed (${chart.compareLabel})` },
  ];

  return (
    <Phantom loading={isLoading}>
      <Reveal as="section" className={cn(panelClassName, "flex h-full min-w-0 flex-col p-4 sm:p-5")}>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="min-w-0">
            <PanelHeading icon={ChartColumn} title="Task completion" />
            <p className="mt-0.5 text-sm text-muted-foreground sm:pl-7.5">
              <span className="tabular-nums">{chart.primaryTotal}</span> completed vs <span className="tabular-nums">{chart.compareTotal}</span>
              {growthLabel ? ` (${growthLabel})` : ""}
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <OptionDropdown
              label="Month"
              value={primaryMonth}
              onChange={setPrimaryMonth}
              options={monthOptions}
              className="w-36 bg-card"
            />
            <span className="text-sm text-muted-foreground">vs</span>
            <OptionDropdown
              label="Compare with"
              value={compareMonth}
              onChange={setCompareMonth}
              options={monthOptions}
              className="w-36 bg-card"
            />
          </div>
        </div>
        <div
          className="mt-4 min-h-64 flex-1"
          role="img"
          aria-label={`Tasks completed per day: ${chart.primaryTotal} in ${chart.primaryLabel}, ${chart.compareTotal} in ${chart.compareLabel}.`}
        >
          {!isLoading && <CompletionAreaChart chart={chart} />}
        </div>
        <div className="mt-3 grid gap-x-4 gap-y-3 rounded-lg border border-border p-3 min-[420px]:grid-cols-3 min-[420px]:divide-x min-[420px]:divide-border">
          {totals.map((total) => (
            <div key={total.label} className="min-w-0 min-[420px]:pl-4 min-[420px]:first:pl-0">
              <p className="flex items-center gap-2 text-xl leading-tight tabular-nums">
                <span aria-hidden="true" className={cn("size-2 rounded-full", total.dot)} />
                {total.value}
              </p>
              <p className="mt-0.5 text-xs text-muted-foreground">{total.label}</p>
            </div>
          ))}
          <div className="min-w-0 min-[420px]:pl-4">
            {growthLabel ? <StatCardTrend delta={growthLabel} /> : <p className="text-xl leading-tight">–</p>}
            <p className="mt-0.5 text-xs text-muted-foreground">vs previous period</p>
          </div>
        </div>
      </Reveal>
    </Phantom>
  );
}
