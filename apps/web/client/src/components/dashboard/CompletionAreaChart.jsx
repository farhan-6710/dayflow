import { Area, AreaChart, CartesianGrid, Line, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";

const TICK = { fill: "var(--muted-foreground)", fontSize: 12 };
const TOOLTIP_STYLE = {
  background: "var(--popover)",
  color: "var(--popover-foreground)",
  border: "1px solid var(--border)",
  borderRadius: "var(--radius)",
};

/** Tasks completed per day: the chosen month as a filled area, the compare month as a dashed line. */
export default function CompletionAreaChart({ chart }) {
  return (
    <ResponsiveContainer width="100%" height="100%">
      <AreaChart data={chart.points} margin={{ top: 8, right: 8, left: -24, bottom: 0 }}>
        {/* The area fades out towards the bottom */}
        <defs>
          <linearGradient id="completion-fade" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="var(--chart-1)" stopOpacity={0.35} />
            <stop offset="100%" stopColor="var(--chart-1)" stopOpacity={0} />
          </linearGradient>
        </defs>
        <CartesianGrid vertical={false} stroke="var(--border)" />
        <XAxis
          dataKey="day"
          tickLine={false}
          axisLine={false}
          interval="preserveStartEnd"
          minTickGap={24}
          // A longer compare month has days the main month does not, so those drop the month name
          tickFormatter={(day) => (day <= chart.primaryDays ? `${chart.primaryLabel.slice(0, 3)} ${day}` : `${day}`)}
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
          fill="url(#completion-fade)"
          fillOpacity={1}
          style={{ filter: "drop-shadow(var(--brand-glow))" }}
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
