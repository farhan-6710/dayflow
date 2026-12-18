import { DB } from "@/services/supabase/db";
import type { ClientActivityProjectJoinRow } from "@/types/client-activities/clientActivity";

/** Joins each activity to its project so client-wide lists can filter by `project_for` and show the name. */
export const ACTIVITY_PROJECT_JOIN = `project:${DB.PROJECTS.TABLE}!inner(id, name, project_for)` as const;

/** Replaces the joined `project` with its name, which is all the lists show. */
export function withProjectName<T>(row: T & ClientActivityProjectJoinRow): T & { project_name?: string } {
  const { project, ...activity } = row;
  const joined = Array.isArray(project) ? project[0] : project;
  return { ...(activity as T), project_name: joined?.name };
}
