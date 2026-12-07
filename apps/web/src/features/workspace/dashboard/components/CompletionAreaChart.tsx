import { Area, AreaChart, CartesianGrid, Line, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";

import type { TaskCompletionChartProps } from "@/features/workspace/dashboard/types/components";

type CompletionAreaChartProps = {
  chart: TaskCompletionChartProps["chart"];
  /** Days in the main month, so day labels past it (from a longer compare month) drop the month name. */
  primaryDays: number;
};

const TICK = { fill: "var(--muted-foreground)", fontSize: 12 };
const TOOLTIP_STYLE = {
  background: "var(--popover)",
  color: "var(--popover-foreground)",
  border: "1px solid var(--border)",
  borderRadius: "var(--radius)",
};

/** Tasks completed per day: the chosen month as a filled area, the compare month as a dashed line. */
export function CompletionAreaChart({ chart, primaryDays }: CompletionAreaChartProps) {
  return (
    <ResponsiveContainer width="100%" height="100%">
      <AreaChart data={chart.points} margin={{ top: 8, right: 8, left: -24, bottom: 0 }}>
        <CartesianGrid vertical={false} stroke="var(--border)" />
        <XAxis
          dataKey="day"
          tickLine={false}
          axisLine={false}
          interval="preserveStartEnd"
          minTickGap={24}
          tickFormatter={(day: number) => (day <= primaryDays ? `${chart.primaryLabel.slice(0, 3)} ${day}` : `${day}`)}
          tick={TICK}
        />
        <YAxis allowDecimals={false} tickLine={false} axisLine={false} tick={TICK} />
        <Tooltip contentStyle={TOOLTIP_STYLE} labelFormatter={(day) => `Day ${day}`} />
        <Area
          type="monotone"
          dataKey="primary"
          name={chart.primaryLabel}
          stroke="var(--chart-1)"
          strokeWidth={2}
          fill="var(--chart-1)"
          fillOpacity={0.15}
        />
        <Line
          type="monotone"
          dataKey="compare"
          name={chart.compareLabel}
          stroke="var(--chart-3)"
          strokeWidth={1.5}
          strokeDasharray="4 4"
          dot={false}
        />
      </AreaChart>
    </ResponsiveContainer>
  );
}
