import { fetchActivitiesByProjectIds } from "@/services/client-activities/clientActivitiesService";
import { supabase } from "@/services/supabase/supabaseClient";
import type { ClientActivities } from "@/types/client-activities/clientActivity";
import type { PortalProject } from "@/types/client-portal/portalProject";

/** True when the signed-in user is someone's client. Connects them to every client with their email and access on. */
export async function linkClientPortalUser(): Promise<boolean> {
  const { data, error } = await supabase.rpc("link_client_portal_user");
  if (error) throw error;
  return data as boolean;
}

/** The projects shared with the signed-in client, from every freelancer. */
export async function fetchPortalProjects(): Promise<PortalProject[]> {
  const { data, error } = await supabase.rpc("fetch_client_portal_projects");
  if (error) throw error;

  return ((data ?? []) as (PortalProject & { provider_name: string | null })[]).map((project) => ({
    ...project,
    provider_name: project.provider_name?.trim() || "Your freelancer",
  }));
}

/** Every activity on the shared projects, with its project's name. Never the user's own workspace projects. */
export async function fetchPortalActivities(): Promise<ClientActivities> {
  const projects = await fetchPortalProjects();
  const { tasks, meetings, calls } = await fetchActivitiesByProjectIds(projects.map((project) => project.id));

  const projectName = (projectId: string) => projects.find((project) => project.id === projectId)?.name;
  return {
    tasks: tasks.map((task) => ({ ...task, project_name: projectName(task.project_id) })),
    meetings: meetings.map((meeting) => ({ ...meeting, project_name: projectName(meeting.project_id) })),
    calls: calls.map((call) => ({ ...call, project_name: projectName(call.project_id) })),
  };
}
