import { useState } from "react";
import { AnimatePresence } from "framer-motion";

import ActivitiesHeader from "@/components/client-activities/ActivitiesHeader";
import ActivityChat from "@/components/client-activities/ActivityChat";
import ActivityFormDialog from "@/components/client-activities/ActivityFormDialog";
import ActivityTabContent from "@/components/client-activities/ActivityTabContent";
import DeleteActivityDialog from "@/components/client-activities/DeleteActivityDialog";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import FadeIn from "@/components/shared/FadeIn";
import TabFadeIn from "@/components/shared/TabFadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import { buildActivityRows } from "@/utils/client-activities/activityRows";

// Tasks, meetings and the chat with a client. Used by the workspace and the client portal
// activities: the query that loads the activities, from the page
// projectId: on a project page: new activities go to this project
// projects: on a client page: the projects to choose from
// raisedBy: "client" in the client portal, where clients can only change what they raised themselves
export default function ActivitiesSection({
  activities,
  projectId,
  projects,
  canEdit = true,
  raisedBy = "workspace",
}) {
  const [kind, setKind] = useState("task");

  // The open dialogs, null when closed
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // The tasks and meetings as rows. A list across projects also shows each project's name
  const rows = buildActivityRows(activities.data, !projectId);

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (row) => {
    setEditing(null);
    setDeleting(row);
  };

  return (
    <LoadingSkeleton loading={activities.isPending}>
      <FadeIn as="section" className={cn(panelClassName, "@container min-w-0 p-4 sm:p-5")}>
        <ActivitiesHeader
          title={raisedBy === "client" ? "Activities" : "Client Activities"}
          kind={kind}
          onKindChange={setKind}
          rows={activities.data ? rows : null}
          canEdit={canEdit}
          isMainAction={raisedBy === "client"}
          onCreate={() => setEditing("new")}
        />
        <TabFadeIn tab={kind}>
          {kind === "chat" ? (
            <ActivityChat projectId={projectId} projects={projects} canEdit={canEdit} raisedBy={raisedBy} />
          ) : (
            <ActivityTabContent
              activities={activities}
              kind={kind}
              rows={rows[kind]}
              canEdit={canEdit}
              raisedBy={raisedBy}
              onEdit={setEditing}
              onDelete={askToDelete}
            />
          )}
        </TabFadeIn>
        <AnimatePresence>
          {editing && (
            <ActivityFormDialog
              key={editing === "new" ? "new" : editing.id}
              kind={kind}
              row={editing === "new" ? null : editing}
              projectId={projectId}
              projects={projects}
              raisedBy={raisedBy}
              onClose={() => setEditing(null)}
              onDelete={askToDelete}
            />
          )}
        </AnimatePresence>
        <AnimatePresence>
          {deleting && <DeleteActivityDialog key={deleting.id} row={deleting} raisedBy={raisedBy} onClose={() => setDeleting(null)} />}
        </AnimatePresence>
      </FadeIn>
    </LoadingSkeleton>
  );
}
