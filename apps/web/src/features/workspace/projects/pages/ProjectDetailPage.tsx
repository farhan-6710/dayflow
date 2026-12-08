import { useState } from "react";
import { format } from "date-fns";
import { Activity, FileText, LayoutGrid, Link2 } from "lucide-react";

import { ActivitySummaryStats } from "@/features/workspace/client-activities/components/ActivitySummaryStats";
import type { ActivityRows } from "@/features/workspace/client-activities/types/components";
import { ProjectDetailHeader } from "@/features/workspace/projects/components/ProjectDetailHeader";
import { ProjectDetailSections } from "@/features/workspace/projects/components/ProjectDetailSections";
import { ProjectDetailSkeleton } from "@/features/workspace/projects/components/ProjectDetailSkeleton";
import { ProjectUnavailable } from "@/features/workspace/projects/components/ProjectUnavailable";
import { useProjectDetail } from "@/features/workspace/projects/hooks/useProjectDetail";
import { ConfirmationModal } from "@/shared/components/ConfirmationModal";
import { ErrorBanner } from "@/shared/components/ErrorBanner";
import { UnderlineTabs } from "@/shared/components/UnderlineTabs";
import { usePageBreadcrumbs } from "@/shared/hooks/usePageBreadcrumbs";
import { ProjectFormDialog } from "@/shared/projects/components/ProjectFormDialog";

export function ProjectDetailPage() {
  const page = useProjectDetail();
  const { project } = page;
  const [tab, setTab] = useState("overview");
  usePageBreadcrumbs(project ? [{ label: project.name }] : []);
  const [activityRows, setActivityRows] = useState<ActivityRows | null>(null);

  if (page.loading) {
    return <ProjectDetailSkeleton />;
  }
  if (!project) {
    return <ProjectUnavailable error={page.error} onRetry={page.reload} />;
  }

  const forClient = Boolean(project.project_for);
  const tabs = [
    { value: "overview", label: "Overview", icon: LayoutGrid },
    { value: "notes", label: "Notes", icon: FileText },
    { value: "references", label: "References", icon: Link2 },
    ...(forClient ? [{ value: "activities", label: "Activities", icon: Activity }] : []),
  ];
  const updated = format(new Date(project.updated_at), "MMM d, yyyy");

  return (
    <>
      <ProjectDetailHeader
        project={project}
        updatedLabel={updated}
        updatingStatus={page.updatingStatus}
        onEdit={() => page.setEditOpen(true)}
        onToggleActive={() => void page.toggleActive()}
        onDelete={() => page.setDeleteOpen(true)}
      />

      <div className="grid min-w-0 grid-cols-1 gap-4">
        {page.error ? <ErrorBanner message={page.error} onRetry={page.reload} /> : null}
        <div className="border-b border-border">
          <UnderlineTabs label="Project sections" value={tab} onChange={setTab} options={tabs} />
        </div>
        {forClient && tab === "overview" ? <ActivitySummaryStats rows={activityRows} /> : null}
        <ProjectDetailSections
          project={project}
          tab={tab}
          updatedLabel={updated}
          notes={page.notes}
          onDeleteNote={page.handleDeleteNote}
          onReorderNotes={(ids) => void page.handleReorderNotes(ids)}
          links={page.links}
          linksApi={page.linksApi}
          onLinksChange={page.setLinks}
          onActivityRowsChange={setActivityRows}
        />
      </div>

      <ProjectFormDialog
        open={page.editOpen}
        onOpenChange={page.setEditOpen}
        project={project}
        clients={page.clients}
        onSaved={page.setProject}
        onDelete={() => {
          page.setEditOpen(false);
          page.setDeleteOpen(true);
        }}
      />
      <ConfirmationModal
        open={page.deleteOpen}
        onOpenChange={page.setDeleteOpen}
        title={`Delete ${project.name}?`}
        description="This also deletes all of its notes, and can't be undone."
        confirmLabel="Delete project"
        confirmVariant="destructive"
        loading={page.deleting}
        onConfirm={page.confirmDelete}
      />
    </>
  );
}
