import { ACTIVITY_PROJECT_JOIN, withProjectName } from "@/services/client-activities/activityProjectJoin";
import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type {
  ClientActivityProjectJoinRow,
  ClientActivityTask,
  CreateClientActivityTaskInput,
  UpdateClientActivityTaskInput,
} from "@/types/client-activities/clientActivity";

const TASKS = DB.CLIENT_ACTIVITY_TASKS;

export async function fetchClientActivityTasksByProjectIds(projectIds: string[]): Promise<ClientActivityTask[]> {
  const { data, error } = await supabase
    .from(TASKS.TABLE)
    .select(TASKS.SELECT)
    .in("project_id", projectIds)
    .order("created_at", { ascending: false });

  if (error) throw error;
  return (data ?? []) as ClientActivityTask[];
}

export async function fetchClientActivityTasksByClientId(clientId: string): Promise<ClientActivityTask[]> {
  const { data, error } = await supabase
    .from(TASKS.TABLE)
    .select(`${TASKS.SELECT}, ${ACTIVITY_PROJECT_JOIN}`)
    .eq("project.project_for", clientId)
    .order("created_at", { ascending: false });

  if (error) throw error;
  return ((data ?? []) as (ClientActivityTask & ClientActivityProjectJoinRow)[]).map(withProjectName);
}

export async function createClientActivityTask(
  projectId: string,
  input: CreateClientActivityTaskInput,
): Promise<ClientActivityTask> {
  if (!projectId.trim()) throw new Error("Project is required.");
  const title = input.title.trim();
  if (!title) throw new Error("Task title is required.");

  const { data, error } = await supabase
    .from(TASKS.TABLE)
    .insert({
      project_id: projectId,
      title,
      description: input.description?.trim() || null,
      priority: input.priority,
      status: input.status,
      eta_date: input.etaDate,
      eta_time: input.etaTime,
      raised_by: input.raisedBy ?? "workspace",
    })
    .select(TASKS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to create activity task.");
  return data as ClientActivityTask;
}

export async function updateClientActivityTask(
  taskId: string,
  input: UpdateClientActivityTaskInput,
): Promise<ClientActivityTask> {
  const cols: Record<string, unknown> = {};
  if (input.title !== undefined) {
    const title = input.title.trim();
    if (!title) throw new Error("Task title is required.");
    cols.title = title;
  }
  if (input.description !== undefined) cols.description = input.description?.trim() || null;
  if (input.priority !== undefined) cols.priority = input.priority;
  if (input.status !== undefined) cols.status = input.status;
  if (input.etaDate !== undefined) cols.eta_date = input.etaDate;
  if (input.etaTime !== undefined) cols.eta_time = input.etaTime;

  const { data, error } = await supabase
    .from(TASKS.TABLE)
    .update(cols)
    .eq("id", taskId)
    .select(TASKS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to update activity task.");
  return data as ClientActivityTask;
}

export async function deleteClientActivityTask(taskId: string): Promise<void> {
  const { error } = await supabase.from(TASKS.TABLE).delete().eq("id", taskId);
  if (error) throw new Error(error.message ?? "Failed to delete activity task.");
}
