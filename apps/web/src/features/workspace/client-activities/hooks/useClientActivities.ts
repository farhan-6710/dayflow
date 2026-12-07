import { useCallback, useMemo } from "react";

import {
  ACTIVITY_KIND_LABELS,
  useActivityRowActions,
} from "@/features/workspace/client-activities/hooks/useActivityRowActions";
import type { ActivityKind, ClientActivitiesBlockProps } from "@/features/workspace/client-activities/types/components";
import type {
  CreateClientActivityCallInput,
  CreateClientActivityMeetingInput,
  CreateClientActivityTaskInput,
} from "@/features/workspace/client-activities/types/types";
import { buildActivityRows } from "@/features/workspace/client-activities/utils/activityRows";
import {
  createClientActivityCall,
  fetchClientActivityCallsByClientId,
  fetchClientActivityCallsByProjectId,
  updateClientActivityCall,
} from "@/services/clientActivityCallsService";
import {
  createClientActivityMeeting,
  fetchClientActivityMeetingsByClientId,
  fetchClientActivityMeetingsByProjectId,
  updateClientActivityMeeting,
} from "@/services/clientActivityMeetingsService";
import {
  createClientActivityTask,
  fetchClientActivityTasksByClientId,
  fetchClientActivityTasksByProjectId,
  updateClientActivityTask,
} from "@/services/clientActivityTasksService";
import { useLoadData } from "@/shared/hooks/useLoadData";
import { showToast } from "@/shared/utils/showToast";

/** Tasks, meetings and calls for one project or one client, with save and row actions. */
export function useClientActivities(props: ClientActivitiesBlockProps) {
  const { activityRaisedBy = "workspace", onChange } = props;
  const projectId = props.scope === "project" ? props.projectId : undefined;
  const clientId = props.scope === "client" ? props.clientId : undefined;

  const loader = useCallback(async () => {
    const [tasks, meetings, calls] = projectId
      ? await Promise.all([
          fetchClientActivityTasksByProjectId(projectId),
          fetchClientActivityMeetingsByProjectId(projectId),
          fetchClientActivityCallsByProjectId(projectId),
        ])
      : await Promise.all([
          fetchClientActivityTasksByClientId(clientId ?? ""),
          fetchClientActivityMeetingsByClientId(clientId ?? ""),
          fetchClientActivityCallsByClientId(clientId ?? ""),
        ]);
    return { tasks, meetings, calls };
  }, [projectId, clientId]);
  const { data, loading, error, reload } = useLoadData(loader, "Couldn't load client activities.");

  const showProject = props.scope === "client";
  const rows = useMemo(() => buildActivityRows(data, showProject), [data, showProject]);

  function refresh() {
    reload();
    onChange?.();
  }
  const rowActions = useActivityRowActions(refresh);

  /** Shows the outcome, refreshes, and rethrows so the dialog stays open on failure. */
  async function runSave(kind: ActivityKind, isUpdate: boolean, action: () => Promise<unknown>) {
    try {
      await action();
      showToast("success", `${ACTIVITY_KIND_LABELS[kind]} ${isUpdate ? "updated" : "created"}.`);
      refresh();
    } catch (saveError) {
      console.error(`Failed to save ${kind}:`, saveError);
      showToast("error", saveError instanceof Error ? saveError.message : `Couldn't save the ${kind}.`);
      throw saveError;
    }
  }

  function saveTask(id: string | null, project: string, input: CreateClientActivityTaskInput) {
    return runSave("task", Boolean(id), () =>
      id ? updateClientActivityTask(id, input) : createClientActivityTask(project, { ...input, raisedBy: activityRaisedBy }),
    );
  }

  function saveMeeting(id: string | null, project: string, input: CreateClientActivityMeetingInput) {
    return runSave("meeting", Boolean(id), () =>
      id
        ? updateClientActivityMeeting(id, input)
        : createClientActivityMeeting(project, { ...input, raisedBy: activityRaisedBy }),
    );
  }

  function saveCall(id: string | null, project: string, input: CreateClientActivityCallInput) {
    return runSave("call", Boolean(id), () =>
      id ? updateClientActivityCall(id, input) : createClientActivityCall(project, { ...input, raisedBy: activityRaisedBy }),
    );
  }

  return { rows, loading, error, reload, saveTask, saveMeeting, saveCall, ...rowActions };
}
