import type { UseQueryResult } from "@tanstack/react-query";

import ClientActivitiesBlock from "@/components/client-activities/ClientActivitiesBlock";
import ClientChat from "@/components/clients/ClientChat";
import ClientProjectsSection from "@/components/clients/ClientProjectsSection";
import ClientSummary from "@/components/clients/ClientSummary";
import { cn } from "@/lib/utils";
import type { ClientActivities } from "@/types/client-activities/clientActivity";
import type { Client } from "@/types/clients/client";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";
import type { Project } from "@/types/projects/project";

type ClientDetailSectionsProps = {
  client: Client;
  tab: string;
  projects: Project[];
  messages: ClientChatMessage[];
  activities: UseQueryResult<ClientActivities>;
};

// Projects, activities and the conversation, with the client's details beside them.
// Other tabs only hide the sections, so a chat draft is never lost.
export default function ClientDetailSections({ client, tab, projects, messages, activities }: ClientDetailSectionsProps) {
  const isOverview = tab === "overview";

  return (
    <div className={cn("grid min-w-0 items-start gap-4", isOverview && "xl:grid-cols-[minmax(0,1fr)_22rem]")}>
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className={cn("min-w-0", !isOverview && tab !== "projects" && "hidden")}>
          <ClientProjectsSection client={client} projects={projects} />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "activities" && "hidden")}>
          <ClientActivitiesBlock
            activities={activities}
            projects={projects.filter((project) => project.is_active)}
            canEdit={client.is_active}
          />
        </div>
        <div className={cn("min-w-0", !isOverview && tab !== "conversation" && "hidden")}>
          <ClientChat client={client} messages={messages} />
        </div>
      </div>
      <div className={cn(isOverview ? "min-w-0 xl:sticky xl:top-4" : "hidden")}>
        <ClientSummary client={client} />
      </div>
    </div>
  );
}
