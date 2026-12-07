import { ClientActivitiesBlock } from "@/features/workspace/client-activities/components/ClientActivitiesBlock";
import type { ActivityRows } from "@/features/workspace/client-activities/types/components";
import { ProjectDetailsPanel } from "@/features/workspace/projects/components/ProjectDetailsPanel";
import { ProjectNotesTable } from "@/features/workspace/projects/components/ProjectNotesTable";
import { ReferenceLinksSection } from "@/features/workspace/projects/components/ReferenceLinksSection";
import type { ReferenceLinksApi } from "@/features/workspace/projects/types/components";
import { cn } from "@/shared/lib/utils";
import type { Note, Project, ProjectReferenceLink } from "@/shared/types/types";

type ProjectDetailSectionsProps = {
  project: Project;
  tab: string;
  updatedLabel: string;
  notes: Note[];
  onDeleteNote: (note: Note) => Promise<void>;
  onReorderNotes: (orderedIds: string[]) => void;
  links: ProjectReferenceLink[];
  linksApi: ReferenceLinksApi<ProjectReferenceLink>;
  onLinksChange: (update: (links: ProjectReferenceLink[]) => ProjectReferenceLink[]) => void;
  onActivityRowsChange: (rows: ActivityRows) => void;
};

/**
 * Notes and activities in the work column, details and references in the rail. Sections stay
 * mounted across tabs (only hidden), so nothing refetches or loses its search.
 */
export function ProjectDetailSections({
  project,
  tab,
  updatedLabel,
  notes,
  onDeleteNote,
  onReorderNotes,
  links,
  linksApi,
  onLinksChange,
  onActivityRowsChange,
}: ProjectDetailSectionsProps) {
  const showOn = (section: string) => (tab === "overview" || tab === section ? "min-w-0" : "hidden");
  const hideRail = tab === "notes" || tab === "activities";

  return (
    <div className={cn("grid min-w-0 items-start gap-4", tab === "overview" && "xl:grid-cols-[minmax(0,1fr)_22rem]")}>
      <div className={cn("grid min-w-0 grid-cols-1 gap-4", tab === "references" && "hidden")}>
        <div className={showOn("notes")}>
          <ProjectNotesTable
            projectId={project.id}
            projectName={project.name}
            notes={notes}
            canAddNote={project.is_active}
            onDeleteNote={onDeleteNote}
            onReorderNotes={onReorderNotes}
          />
        </div>
        {project.project_for ? (
          <div className={showOn("activities")}>
            <ClientActivitiesBlock
              scope="project"
              projectId={project.id}
              canEdit={project.is_active}
              onRowsChange={onActivityRowsChange}
            />
          </div>
        ) : null}
      </div>
      <div className={cn("grid min-w-0 grid-cols-1 gap-4", hideRail && "hidden", tab === "overview" && "xl:sticky xl:top-4")}>
        <div className={showOn("")}>
          <ProjectDetailsPanel project={project} updatedLabel={updatedLabel} />
        </div>
        <div className={showOn("references")}>
          <ReferenceLinksSection
            links={links}
            canEdit={project.is_active}
            ownerLabel="project"
            api={linksApi}
            onLinksChange={onLinksChange}
          />
        </div>
      </div>
    </div>
  );
}
