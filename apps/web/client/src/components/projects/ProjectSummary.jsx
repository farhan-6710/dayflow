import { format } from "date-fns";
import { CalendarPlus, Clock, FileText, Users } from "lucide-react";
import { Link } from "react-router";

import { buildClientPath } from "@/constants/routes/workspaceRoutes";

// The client, the dates and what is inside, in one row under the project's name
export default function ProjectSummary({ project, notesCount, linksCount }) {
  const facts = [
    {
      icon: Users,
      label: "Client",
      value: project.project_for ? (
        <Link to={buildClientPath(project.project_for)} className="underline decoration-border underline-offset-4 hover:decoration-foreground">
          {project.project_for_label}
        </Link>
      ) : (
        project.project_for_label
      ),
    },
    { icon: FileText, label: "Inside", value: `${notesCount} ${notesCount === 1 ? "note" : "notes"}, ${linksCount} ${linksCount === 1 ? "link" : "links"}` },
    { icon: Clock, label: "Last updated", value: format(new Date(project.updated_at), "MMM d, yyyy") },
    { icon: CalendarPlus, label: "Created", value: format(new Date(project.created_at), "MMM d, yyyy") },
  ];

  return (
    <dl className="mt-5 grid grid-cols-2 gap-x-4 gap-y-5 border-t border-border pt-5 md:grid-cols-4">
      {facts.map(({ icon: Icon, label, value }) => (
        <div key={label} className="min-w-0">
          <dt className="flex items-center gap-1.5 text-xs text-muted-foreground">
            <Icon className="size-3.5 shrink-0" aria-hidden="true" />
            {label}
          </dt>
          <dd className="mt-1.5 break-words">{value}</dd>
        </div>
      ))}
    </dl>
  );
}
