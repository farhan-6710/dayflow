import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ProjectDetailsPanel from "@/components/projects/ProjectDetailsPanel";
import ProjectNotesTable from "@/components/projects/ProjectNotesTable";
import ReferenceLinksSection from "@/components/reference-links/ReferenceLinksSection";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import {
  createProjectReferenceLink,
  deleteProjectReferenceLink,
  updateProjectReferenceLink,
} from "@/services/projects/projectReferenceLinksService";

// Details and activities in the main column, notes and links beside them.
// Other tabs only hide the sections, so a search or an open dialog is never lost.
export default function ProjectDetailSections({ project, tab, notes, links, activities }) {
  const isOverview = tab === "overview";

  return (
    <div className={cn("grid min-w-0 items-start gap-4", isOverview && "xl:grid-cols-[minmax(0,1fr)_24rem]")}>
      <div className={cn("grid min-w-0 grid-cols-1 gap-4", !isOverview && tab !== "activities" && "hidden")}>
        <div className={cn("min-w-0", !isOverview && "hidden")}>
          <ProjectDetailsPanel project={project} />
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
            createLink={(input) => createProjectReferenceLink(project.id, input)}
            updateLink={updateProjectReferenceLink}
            deleteLink={deleteProjectReferenceLink}
          />
        </div>
      </div>
    </div>
  );
}
