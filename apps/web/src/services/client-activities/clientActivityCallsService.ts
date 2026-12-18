import { ACTIVITY_PROJECT_JOIN, withProjectName } from "@/services/client-activities/activityProjectJoin";
import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type {
  ClientActivityCall,
  ClientActivityProjectJoinRow,
  CreateClientActivityCallInput,
  UpdateClientActivityCallInput,
} from "@/types/client-activities/clientActivity";

const CALLS = DB.CLIENT_ACTIVITY_CALLS;
const DURATION_ERROR = "Call duration must be greater than zero.";

export async function fetchClientActivityCallsByProjectIds(projectIds: string[]): Promise<ClientActivityCall[]> {
  const { data, error } = await supabase
    .from(CALLS.TABLE)
    .select(CALLS.SELECT)
    .in("project_id", projectIds)
    .order("start_date", { ascending: true });

  if (error) throw error;
  return (data ?? []) as ClientActivityCall[];
}

export async function fetchClientActivityCallsByClientId(clientId: string): Promise<ClientActivityCall[]> {
  const { data, error } = await supabase
    .from(CALLS.TABLE)
    .select(`${CALLS.SELECT}, ${ACTIVITY_PROJECT_JOIN}`)
    .eq("project.project_for", clientId)
    .order("start_date", { ascending: true });

  if (error) throw error;
  return ((data ?? []) as (ClientActivityCall & ClientActivityProjectJoinRow)[]).map(withProjectName);
}

export async function createClientActivityCall(
  projectId: string,
  input: CreateClientActivityCallInput,
): Promise<ClientActivityCall> {
  if (!projectId.trim()) throw new Error("Project is required.");
  const title = input.title.trim();
  if (!title) throw new Error("Call title is required.");
  if (input.durationMinutes <= 0) throw new Error(DURATION_ERROR);

  const { data, error } = await supabase
    .from(CALLS.TABLE)
    .insert({
      project_id: projectId,
      title,
      description: input.description?.trim() || null,
      status: input.status,
      start_date: input.startDate,
      start_time: input.startTime,
      duration_minutes: input.durationMinutes,
      raised_by: input.raisedBy ?? "workspace",
    })
    .select(CALLS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to create activity call.");
  return data as ClientActivityCall;
}

export async function updateClientActivityCall(
  callId: string,
  input: UpdateClientActivityCallInput,
): Promise<ClientActivityCall> {
  const cols: Record<string, unknown> = {};
  if (input.title !== undefined) {
    const title = input.title.trim();
    if (!title) throw new Error("Call title is required.");
    cols.title = title;
  }
  if (input.description !== undefined) cols.description = input.description?.trim() || null;
  if (input.status !== undefined) cols.status = input.status;
  if (input.startDate !== undefined) cols.start_date = input.startDate;
  if (input.startTime !== undefined) cols.start_time = input.startTime;
  if (input.durationMinutes !== undefined) {
    if (input.durationMinutes <= 0) throw new Error(DURATION_ERROR);
    cols.duration_minutes = input.durationMinutes;
  }

  const { data, error } = await supabase
    .from(CALLS.TABLE)
    .update(cols)
    .eq("id", callId)
    .select(CALLS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to update activity call.");
  return data as ClientActivityCall;
}

export async function deleteClientActivityCall(callId: string): Promise<void> {
  const { error } = await supabase.from(CALLS.TABLE).delete().eq("id", callId);
  if (error) throw new Error(error.message ?? "Failed to delete activity call.");
}
