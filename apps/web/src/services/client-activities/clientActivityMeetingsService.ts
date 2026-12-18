import { ACTIVITY_PROJECT_JOIN, withProjectName } from "@/services/client-activities/activityProjectJoin";
import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type {
  ClientActivityMeeting,
  ClientActivityProjectJoinRow,
  CreateClientActivityMeetingInput,
  UpdateClientActivityMeetingInput,
} from "@/types/client-activities/clientActivity";

const MEETINGS = DB.CLIENT_ACTIVITY_MEETINGS;

export async function fetchClientActivityMeetingsByProjectIds(projectIds: string[]): Promise<ClientActivityMeeting[]> {
  const { data, error } = await supabase
    .from(MEETINGS.TABLE)
    .select(MEETINGS.SELECT)
    .in("project_id", projectIds)
    .order("from_date", { ascending: true });

  if (error) throw error;
  return (data ?? []) as ClientActivityMeeting[];
}

export async function fetchClientActivityMeetingsByClientId(clientId: string): Promise<ClientActivityMeeting[]> {
  const { data, error } = await supabase
    .from(MEETINGS.TABLE)
    .select(`${MEETINGS.SELECT}, ${ACTIVITY_PROJECT_JOIN}`)
    .eq("project.project_for", clientId)
    .order("from_date", { ascending: true });

  if (error) throw error;
  return ((data ?? []) as (ClientActivityMeeting & ClientActivityProjectJoinRow)[]).map(withProjectName);
}

export async function createClientActivityMeeting(
  projectId: string,
  input: CreateClientActivityMeetingInput,
): Promise<ClientActivityMeeting> {
  if (!projectId.trim()) throw new Error("Project is required.");
  const title = input.title.trim();
  if (!title) throw new Error("Meeting title is required.");

  const { data, error } = await supabase
    .from(MEETINGS.TABLE)
    .insert({
      project_id: projectId,
      title,
      description: input.description?.trim() || null,
      status: input.status,
      from_date: input.fromDate,
      from_time: input.fromTime,
      to_date: input.toDate,
      to_time: input.toTime,
      venue: input.venue,
      raised_by: input.raisedBy ?? "workspace",
    })
    .select(MEETINGS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to create activity meeting.");
  return data as ClientActivityMeeting;
}

export async function updateClientActivityMeeting(
  meetingId: string,
  input: UpdateClientActivityMeetingInput,
): Promise<ClientActivityMeeting> {
  const cols: Record<string, unknown> = {};
  if (input.title !== undefined) {
    const title = input.title.trim();
    if (!title) throw new Error("Meeting title is required.");
    cols.title = title;
  }
  if (input.description !== undefined) cols.description = input.description?.trim() || null;
  if (input.status !== undefined) cols.status = input.status;
  if (input.fromDate !== undefined) cols.from_date = input.fromDate;
  if (input.fromTime !== undefined) cols.from_time = input.fromTime;
  if (input.toDate !== undefined) cols.to_date = input.toDate;
  if (input.toTime !== undefined) cols.to_time = input.toTime;
  if (input.venue !== undefined) cols.venue = input.venue;

  const { data, error } = await supabase
    .from(MEETINGS.TABLE)
    .update(cols)
    .eq("id", meetingId)
    .select(MEETINGS.SELECT)
    .single();

  if (error) throw new Error(error.message ?? "Failed to update activity meeting.");
  return data as ClientActivityMeeting;
}

export async function deleteClientActivityMeeting(meetingId: string): Promise<void> {
  const { error } = await supabase.from(MEETINGS.TABLE).delete().eq("id", meetingId);
  if (error) throw new Error(error.message ?? "Failed to delete activity meeting.");
}
