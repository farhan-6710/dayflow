import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Activity, Folder, LayoutGrid, MessageSquare } from "lucide-react";
import { useParams } from "react-router";

import ActivitySummaryStats from "@/components/client-activities/ActivitySummaryStats";
import ClientDetailHeader from "@/components/clients/ClientDetailHeader";
import ClientDetailSections from "@/components/clients/ClientDetailSections";
import ClientDetailSkeleton from "@/components/clients/ClientDetailSkeleton";
import ClientUnavailable from "@/components/clients/ClientUnavailable";
import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { usePageBreadcrumbs } from "@/hooks/layout/usePageBreadcrumbs";
import { fetchActivitiesByClientId } from "@/services/client-activities/clientActivitiesService";
import { fetchClientChatMessages } from "@/services/clients/clientChatMessagesService";
import { fetchClientById } from "@/services/clients/clientsService";
import { fetchProjectsByClientId } from "@/services/projects/projectsService";

const TABS = [
  { value: "overview", label: "Overview", icon: LayoutGrid },
  { value: "projects", label: "Projects", icon: Folder },
  { value: "activities", label: "Activities", icon: Activity },
  { value: "conversation", label: "Conversation", icon: MessageSquare },
];

export default function ClientDetailPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Get the client id from the URL
  const { id: clientId = "" } = useParams();

  const [tab, setTab] = useState("overview");

  // Get the client
  const clientQuery = useQuery({
    queryKey: QUERY_KEYS.CLIENT(clientId),
    queryFn: () => fetchClientById(clientId),
  });

  // Get the client's projects
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS_OF_CLIENT(clientId),
    queryFn: () => fetchProjectsByClientId(userId, clientId),
  });

  // Get the conversation
  const messages = useQuery({
    queryKey: QUERY_KEYS.CLIENT_MESSAGES(clientId),
    queryFn: () => fetchClientChatMessages(clientId),
  });

  // Get the client's activities, which show their own loading and error
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_CLIENT(clientId),
    queryFn: () => fetchActivitiesByClientId(clientId),
  });

  // Only the owner opens a client here
  const client = clientQuery.data?.owner_user_id === userId ? clientQuery.data : null;

  usePageBreadcrumbs(client ? [{ label: client.company_name }] : []);

  // Load everything that failed again
  const retry = () => {
    if (clientQuery.isError) void clientQuery.refetch();
    if (projects.isError) void projects.refetch();
    if (messages.isError) void messages.refetch();
  };

  // If something could not be loaded, show the error message
  if (clientQuery.isLoadingError || projects.isLoadingError || messages.isLoadingError) {
    return <ClientUnavailable error="Couldn't load this client." onRetry={retry} />;
  }

  // While the data is loading, show the page's skeleton
  if (clientQuery.isPending || projects.isPending || messages.isPending) {
    return <ClientDetailSkeleton />;
  }

  // If the client does not exist, say so
  if (!client) {
    return <ClientUnavailable error={null} onRetry={retry} />;
  }

  // Render the client page
  return (
    <>
      <ClientDetailHeader client={client} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className="border-b border-border">
          <UnderlineTabs label="Client sections" value={tab} onChange={setTab} options={TABS} />
        </div>
        {tab === "overview" && <ActivitySummaryStats activities={activities.data} />}
        <ClientDetailSections
          client={client}
          tab={tab}
          projects={projects.data}
          messages={messages.data}
          activities={activities}
        />
      </div>
    </>
  );
}
