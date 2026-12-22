import { ListChecks, Video } from "lucide-react";
import { Link } from "react-router";

import TaskStatusBadge from "@/components/tasks/TaskStatusBadge";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";

// A client task or meeting in the day panel. It opens its project, where it can be changed
export default function CalendarActivityRow({ item }) {
  const Icon = item.kind === "meeting" ? Video : ListChecks;

  return (
    <li>
      <Link
        to={buildProjectPath(item.projectId)}
        className="flex items-start gap-3 rounded-xl border border-border bg-card px-3 py-2.5 outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50"
      >
        <Icon className="mt-0.5 size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        <span className="grid min-w-0 flex-1 justify-items-start gap-1">
          <span className="max-w-full truncate">{item.title}</span>
          <TaskStatusBadge status={item.status} />
          <span className="max-w-full truncate text-xs text-muted-foreground">
            {[item.time, item.detail].filter(Boolean).join(" · ")}
          </span>
        </span>
      </Link>
    </li>
  );
}
