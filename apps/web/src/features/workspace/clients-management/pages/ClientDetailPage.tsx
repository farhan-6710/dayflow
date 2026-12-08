import { useState } from "react";
import { Activity, Folder, LayoutGrid, MessageSquare } from "lucide-react";

import { ActivitySummaryStats } from "@/features/workspace/client-activities/components/ActivitySummaryStats";
import { ClientActivitiesBlock } from "@/features/workspace/client-activities/components/ClientActivitiesBlock";
import type { ActivityRows } from "@/features/workspace/client-activities/types/components";
import { ClientChat } from "@/features/workspace/clients-management/components/ClientChat";
import { ClientDetailHeader } from "@/features/workspace/clients-management/components/ClientDetailHeader";
import { ClientDialog } from "@/features/workspace/clients-management/components/ClientDialog";
import { ClientProjectsSection } from "@/features/workspace/clients-management/components/ClientProjectsSection";
import { ClientSummary } from "@/features/workspace/clients-management/components/ClientSummary";
import { ClientUnavailable } from "@/features/workspace/clients-management/components/ClientUnavailable";
import { DELETE_CLIENT_DESCRIPTION } from "@/features/workspace/clients-management/constants/copy";
import { useClientDetail } from "@/features/workspace/clients-management/hooks/useClientDetail";
import { ClientDetailSkeleton } from "@/features/workspace/clients-management/components/ClientDetailSkeleton";
import { ConfirmationModal } from "@/shared/components/ConfirmationModal";
import { ErrorBanner } from "@/shared/components/ErrorBanner";
import { UnderlineTabs } from "@/shared/components/UnderlineTabs";
import { usePageBreadcrumbs } from "@/shared/hooks/usePageBreadcrumbs";
import { cn } from "@/shared/lib/utils";
import { ProjectFormDialog } from "@/shared/projects/components/ProjectFormDialog";

const TABS = [
  { value: "overview", label: "Overview", icon: LayoutGrid },
  { value: "projects", label: "Projects", icon: Folder },
  { value: "activities", label: "Activities", icon: Activity },
  { value: "conversation", label: "Conversation", icon: MessageSquare },
];

export function ClientDetailPage() {
  const page = useClientDetail();
  const { client } = page;
  const [tab, setTab] = useState("overview");
  usePageBreadcrumbs(client ? [{ label: client.company_name }] : []);
  const [activityRows, setActivityRows] = useState<ActivityRows | null>(null);

  if (page.loading) {
    return <ClientDetailSkeleton />;
  }
  if (!client) {
    return <ClientUnavailable error={page.error} onRetry={page.reload} />;
  }

  const showOn = (section: string) => (tab === "overview" || tab === section ? "min-w-0" : "hidden");

  return (
    <>
      <ClientDetailHeader client={client} onEdit={() => page.setEditOpen(true)} onDelete={() => page.setDeleteOpen(true)} />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        {page.error ? <ErrorBanner message={page.error} onRetry={page.reload} /> : null}
        <div className="border-b border-border">
          <UnderlineTabs label="Client sections" value={tab} onChange={setTab} options={TABS} />
        </div>
        {tab === "overview" ? <ActivitySummaryStats rows={activityRows} /> : null}
        {/* Sections stay mounted across tabs, so nothing refetches or loses a chat draft. */}
        <div className={cn("grid min-w-0 items-start gap-4", tab === "overview" && "xl:grid-cols-[minmax(0,1fr)_22rem]")}>
          <div className="grid min-w-0 grid-cols-1 gap-4">
            <div className={showOn("projects")}>
              <ClientProjectsSection
                projects={page.projects}
                canAdd={client.is_active}
                onAdd={() => page.setProjectDialogOpen(true)}
              />
            </div>
            <div className={showOn("activities")}>
              <ClientActivitiesBlock
                scope="client"
                clientId={client.id}
                projects={page.projects.filter((project) => project.is_active)}
                canEdit={client.is_active}
                onRowsChange={setActivityRows}
              />
            </div>
            <div className={showOn("conversation")}>
              <ClientChat
                clientId={client.id}
                clientLabel={client.company_name}
                messages={page.messages}
                onMessagesChange={page.setMessages}
              />
            </div>
          </div>
          <div className={cn(tab === "overview" ? "min-w-0 xl:sticky xl:top-4" : "hidden")}>
            <ClientSummary client={client} />
          </div>
        </div>
      </div>
      <ClientDialog
        open={page.editOpen}
        onOpenChange={page.setEditOpen}
        client={client}
        onSaved={page.handleClientSaved}
        onDelete={() => {
          page.setEditOpen(false);
          page.setDeleteOpen(true);
        }}
      />
      <ProjectFormDialog
        open={page.projectDialogOpen}
        onOpenChange={page.setProjectDialogOpen}
        project={null}
        clients={page.clients}
        defaultProjectFor={client.id}
        lockProjectFor
        onSaved={page.handleProjectSaved}
      />
      <ConfirmationModal
        open={page.deleteOpen}
        onOpenChange={page.setDeleteOpen}
        title={`Delete ${client.company_name}?`}
        description={DELETE_CLIENT_DESCRIPTION}
        confirmLabel="Delete client"
        confirmVariant="destructive"
        loading={page.deleting}
        onConfirm={page.confirmDelete}
      />
    </>
  );
}
