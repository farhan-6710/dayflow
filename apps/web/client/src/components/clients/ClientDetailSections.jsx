import ActivitiesSection from "@/components/client-activities/ActivitiesSection";
import ClientPrivateNotes from "@/components/clients/ClientPrivateNotes";
import ClientProjectsSection from "@/components/clients/ClientProjectsSection";
import ClientSummary from "@/components/clients/ClientSummary";
import TabFadeIn from "@/components/shared/TabFadeIn";
import TasksSection from "@/components/tasks/TasksSection";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { fetchTasksByClientId } from "@/services/tasks/tasksService";

// Projects, tasks, activities and private notes, with the client's details beside them.
// Other tabs only hide the sections, so a draft is never lost.
export default function ClientDetailSections({ client, tab, projects, privateNotes, activities }) {
  const isOverview = tab === "overview";

  return (
    <TabFadeIn tab={tab} className={cn("grid min-w-0 items-start gap-4", isOverview && "xl:grid-cols-[minmax(0,1fr)_22rem]")}>
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className={cn("min-w-0", !isOverview && tab !== "projects" && "hidden")}>
          <ClientProjectsSection client={client} projects={projects} />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "tasks" && "hidden")}>
          <TasksSection
            queryKey={QUERY_KEYS.TASKS_OF_CLIENT(client.id)}
            queryFn={() => fetchTasksByClientId(client.id)}
            defaultProjectId={projects[0]?.id ?? ""}
          />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "activities" && "hidden")}>
          <ActivitiesSection
            activities={activities}
            projects={projects.filter((project) => project.is_active)}
            canEdit={client.is_active}
          />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "private-notes" && "hidden")}>
          <ClientPrivateNotes client={client} notes={privateNotes} />
        </div>
      </div>
      <div className={cn(isOverview ? "min-w-0 xl:sticky xl:top-4" : "hidden")}>
        <ClientSummary client={client} />
      </div>
    </TabFadeIn>
  );
}
