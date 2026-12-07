import { useState } from "react";

import type { ActivityKind, ActivityListRow } from "@/features/workspace/client-activities/types/components";
import { isClientActivityOpen } from "@/features/workspace/client-activities/utils/activityFormUtils";
import { deleteClientActivityCall, updateClientActivityCall } from "@/services/clientActivityCallsService";
import { deleteClientActivityMeeting, updateClientActivityMeeting } from "@/services/clientActivityMeetingsService";
import { deleteClientActivityTask, updateClientActivityTask } from "@/services/clientActivityTasksService";
import { showToast } from "@/shared/utils/showToast";

export const ACTIVITY_KIND_LABELS: Record<ActivityKind, string> = { task: "Task", meeting: "Meeting", call: "Call" };

const UPDATE_STATUS = {
  task: updateClientActivityTask,
  meeting: updateClientActivityMeeting,
  call: updateClientActivityCall,
};
const REMOVE = { task: deleteClientActivityTask, meeting: deleteClientActivityMeeting, call: deleteClientActivityCall };

/** Row actions on an activity list: complete or reopen, and delete after confirming. `onDone` refreshes. */
export function useActivityRowActions(onDone: () => void) {
  const [togglingId, setTogglingId] = useState<string | null>(null);
  const [rowToDelete, setRowToDelete] = useState<ActivityListRow | null>(null);
  const [deleting, setDeleting] = useState(false);

  async function toggleStatus(row: ActivityListRow) {
    if (togglingId) {
      return;
    }
    const nextStatus = isClientActivityOpen(row.status) ? "completed" : "pending";
    const { kind } = row.source;
    setTogglingId(row.id);
    try {
      await UPDATE_STATUS[kind](row.id, { status: nextStatus });
      showToast("success", nextStatus === "completed" ? "Marked completed." : "Moved back to open.");
      onDone();
    } catch (toggleError) {
      console.error(`Failed to update ${kind} status:`, toggleError);
      showToast("error", `Couldn't update the ${kind}. Please try again.`);
    } finally {
      setTogglingId(null);
    }
  }

  async function confirmDelete() {
    if (!rowToDelete) {
      return;
    }
    const { kind } = rowToDelete.source;
    setDeleting(true);
    try {
      await REMOVE[kind](rowToDelete.id);
      setRowToDelete(null);
      showToast("success", `${ACTIVITY_KIND_LABELS[kind]} deleted.`);
      onDone();
    } catch (deleteError) {
      console.error(`Failed to delete ${kind}:`, deleteError);
      showToast("error", `Couldn't delete the ${kind}. Please try again.`);
    } finally {
      setDeleting(false);
    }
  }

  return { toggleStatus, togglingId, rowToDelete, setRowToDelete, deleting, confirmDelete };
}
