import { Cell, Pie, PieChart, ResponsiveContainer, Tooltip } from "recharts";

import { CardArt } from "@/components/shared/Art";
import EmptyState from "@/components/shared/EmptyState";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { TASK_STATUS_OPTIONS } from "@/constants/tasks/taskStatus";
import { cn } from "@/lib/utils";

const STATUS_COLORS = {
  todo: "var(--chart-4)",
  in_progress: "var(--chart-1)",
  done: "var(--success)",
  missed: "var(--destructive)",
};

const tooltipStyle = {
  background: "var(--popover)",
  color: "var(--popover-foreground)",
  border: "1px solid var(--border)",
  borderRadius: "var(--radius)",
};

// Pie chart: how many tasks are in each status
export default function TaskStatusChart({ tasks }) {
  // Count the tasks per status. A status without tasks is left out
  const data = TASK_STATUS_OPTIONS.map((status) => ({
    name: status.label,
    value: tasks.filter((task) => task.status === status.value).length,
    color: STATUS_COLORS[status.value],
  })).filter((row) => row.value > 0);

  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <CardArt name="chart" />
      <h2 className="text-xl">Tasks by status</h2>
      {data.length === 0 ? (
        <EmptyState bare className="py-6" image="icon-empty-tasks" title="No tasks yet" description="Add tasks in the Tasks Calendar to see this." />
      ) : (
        <>
          <div
            className="mt-2 h-56"
            role="img"
            aria-label={`Tasks by status: ${data.map((row) => `${row.name} ${row.value}`).join(", ")}.`}
          >
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie data={data} dataKey="value" nameKey="name" innerRadius="55%" outerRadius="85%" paddingAngle={2} stroke="var(--card)">
                  {data.map((row) => (
                    <Cell key={row.name} fill={row.color} />
                  ))}
                </Pie>
                <Tooltip contentStyle={tooltipStyle} />
              </PieChart>
            </ResponsiveContainer>
          </div>
          <ul className="mt-2 grid grid-cols-2 gap-x-4 gap-y-1 text-sm">
            {data.map((row) => (
              <li key={row.name} className="flex items-center gap-2">
                <span aria-hidden="true" className="size-2 shrink-0 rounded-full" style={{ backgroundColor: row.color }} />
                <span className="min-w-0 flex-1 truncate text-muted-foreground">{row.name}</span>
                <span className="tabular-nums">{row.value}</span>
              </li>
            ))}
          </ul>
        </>
      )}
    </Reveal>
  );
}
