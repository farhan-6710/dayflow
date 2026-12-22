import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ProjectDetailsPanel from "@/components/projects/ProjectDetailsPanel";
import ProjectNotesTable from "@/components/projects/ProjectNotesTable";
import ReferenceLinksSection from "@/components/reference-links/ReferenceLinksSection";
import TabReveal from "@/components/shared/TabReveal";
import TasksSection from "@/components/tasks/TasksSection";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import {
  createProjectLink,
  deleteProjectLink,
  updateProjectLink,
} from "@/services/projects/projectLinksService";
import { fetchTasks } from "@/services/tasks/tasksService";

// Details, tasks and activities in the main column, notes and links beside them.
// Other tabs only hide the sections, so a search or an open dialog is never lost.
export default function ProjectDetailSections({ project, tab, notes, links, activities }) {
  const isOverview = tab === "overview";

  return (
    <TabReveal tab={tab} className={cn("grid min-w-0 items-start gap-4", isOverview && "xl:grid-cols-[minmax(0,1fr)_24rem]")}>
      <div className={cn("grid min-w-0 grid-cols-1 gap-4", !isOverview && tab !== "activities" && "hidden")}>
        <div className={cn("min-w-0", !isOverview && "hidden")}>
          <ProjectDetailsPanel project={project} notesCount={notes.length} linksCount={links.length} />
        </div>
        <div className={cn("min-w-0", !isOverview && "hidden")}>
          <TasksSection
            queryKey={QUERY_KEYS.TASKS}
            queryFn={fetchTasks}
            match={(task) => task.project_id === project.id}
            defaultProjectId={project.id}
          />
        </div>
        {project.project_for && (
          <div className="min-w-0">
            <ClientActivitiesBlock activities={activities} projectId={project.id} canEdit={project.is_active} />
          </div>
        )}
      </div>
      <div className={cn("grid min-w-0 grid-cols-1 gap-4", tab === "activities" && "hidden")}>
        <div className={cn("min-w-0", !isOverview && tab !== "notes" && "hidden")}>
          <ProjectNotesTable project={project} notes={notes} />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "references" && "hidden")}>
          <ReferenceLinksSection
            links={links}
            canEdit={project.is_active}
            ownerLabel="project"
            queryKey={QUERY_KEYS.LINKS_OF_PROJECT(project.id)}
            createLink={(input) => createProjectLink({ project_id: project.id, ...input })}
            updateLink={updateProjectLink}
            deleteLink={deleteProjectLink}
          />
        </div>
      </div>
    </TabReveal>
  );
}
