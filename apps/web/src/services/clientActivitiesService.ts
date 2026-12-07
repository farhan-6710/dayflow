import type { ClientActivityProjectJoinRow } from "@/features/workspace/client-activities/types/types";
import { DB } from "@/services/db";
import { supabase } from "@/services/supabaseClient";

/** Joins each activity to its project so client-wide lists can filter by `project_for` and show the name. */
export const ACTIVITY_PROJECT_JOIN = "project:projects!inner(id, name, project_for)";

/** Replaces the joined `project` with its name, which is all the lists show. */
export function withProjectName<T>(row: T & ClientActivityProjectJoinRow): T & { project_name?: string } {
  const { project, ...activity } = row;
  const joined = Array.isArray(project) ? project[0] : project;
  return { ...(activity as T), project_name: joined?.name };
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
