import EmptyState from "@/components/shared/EmptyState";
import ProjectChip from "@/components/shared/ProjectChip";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// A project with its counts
function ProjectActivityRow({ row }) {
  return (
    <tr className="border-b border-border last:border-b-0">
      <td className="py-2 pr-2">
        <span className="flex min-w-0 items-center gap-2.5">
          <ProjectChip color={row.color} className="size-7" />
          <span className="min-w-0 break-words">{row.name}</span>
        </span>
      </td>
      <td className="py-2 text-right tabular-nums">{row.open}</td>
      <td className="py-2 text-right tabular-nums">{row.completed}</td>
    </tr>
  );
}

// Open and completed activities for each project
export default function ProjectActivityTable({ projects, activities }) {
  const allActivities = [...activities.tasks, ...activities.meetings];

  // Count the open and completed activities of each project
  const rows = projects.map((project) => {
    const projectActivities = allActivities.filter((activity) => activity.project_id === project.id);
    const completed = projectActivities.filter((activity) => activity.status === "completed").length;
    return {
      id: project.id,
      name: project.name,
      color: project.color_hex,
      open: projectActivities.length - completed,
      completed,
    };
  });

  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <h2 className="text-xl">By project</h2>
      {rows.length === 0 ? (
        <EmptyState bare className="py-6" image="icon-empty-projects" title="No projects yet" description="Shared projects are counted here." />
      ) : (
        <table className="mt-2 w-full text-sm">
          <thead>
            <tr className="text-xs text-muted-foreground">
              <th scope="col" className="py-2 text-left font-normal">Project</th>
              <th scope="col" className="w-16 py-2 text-right font-normal">Open</th>
              <th scope="col" className="w-16 py-2 text-right font-normal">Done</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <ProjectActivityRow key={row.id} row={row} />
            ))}
          </tbody>
        </table>
      )}
    </FadeIn>
  );
}
