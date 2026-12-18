import {
  deleteClientActivityCall,
  fetchClientActivityCallsByClientId,
  fetchClientActivityCallsByProjectId,
  updateClientActivityCall,
} from "@/services/client-activities/clientActivityCallsService";
import {
  deleteClientActivityMeeting,
  fetchClientActivityMeetingsByClientId,
  fetchClientActivityMeetingsByProjectId,
  updateClientActivityMeeting,
} from "@/services/client-activities/clientActivityMeetingsService";
import {
  deleteClientActivityTask,
  fetchClientActivityTasksByClientId,
  fetchClientActivityTasksByProjectId,
  updateClientActivityTask,
} from "@/services/client-activities/clientActivityTasksService";
import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type { ActivityKind } from "@/types/client-activities/activityRow";
import type { ClientActivities, ClientActivityStatus } from "@/types/client-activities/clientActivity";

// Get the tasks, meetings and calls of one project
export async function fetchActivitiesByProjectId(projectId: string): Promise<ClientActivities> {
  const [tasks, meetings, calls] = await Promise.all([
    fetchClientActivityTasksByProjectId(projectId),
    fetchClientActivityMeetingsByProjectId(projectId),
    fetchClientActivityCallsByProjectId(projectId),
  ]);
  return { tasks, meetings, calls };
}

// Get the tasks, meetings and calls of every project of one client
export async function fetchActivitiesByClientId(clientId: string): Promise<ClientActivities> {
  const [tasks, meetings, calls] = await Promise.all([
    fetchClientActivityTasksByClientId(clientId),
    fetchClientActivityMeetingsByClientId(clientId),
    fetchClientActivityCallsByClientId(clientId),
  ]);
  return { tasks, meetings, calls };
}

// Change only the status. Each kind of activity has its own table
export async function updateActivityStatus(kind: ActivityKind, id: string, status: ClientActivityStatus): Promise<void> {
  if (kind === "task") await updateClientActivityTask(id, { status });
  if (kind === "meeting") await updateClientActivityMeeting(id, { status });
  if (kind === "call") await updateClientActivityCall(id, { status });
}

export async function deleteActivity(kind: ActivityKind, id: string): Promise<void> {
  if (kind === "task") await deleteClientActivityTask(id);
  if (kind === "meeting") await deleteClientActivityMeeting(id);
  if (kind === "call") await deleteClientActivityCall(id);
}

/** Open items across every project this user can see; RLS scopes the rows. */
export async function fetchOpenActivityCounts(): Promise<{ tasks: number; meetings: number; calls: number }> {
  const countOpen = async (table: string) => {
    const { count, error } = await supabase
      .from(table)
      .select("id", { count: "exact", head: true })
      .neq("status", "completed");
    if (error) throw error;
    return count ?? 0;
  };
  const [tasks, meetings, calls] = await Promise.all([
    countOpen(DB.CLIENT_ACTIVITY_TASKS.TABLE),
    countOpen(DB.CLIENT_ACTIVITY_MEETINGS.TABLE),
    countOpen(DB.CLIENT_ACTIVITY_CALLS.TABLE),
  ]);
  return { tasks, meetings, calls };
}
