import { bySortOrder, mapProject, type ProjectRow } from "@/services/projects/projectMapping";
import { supabase } from "@/services/supabase/supabaseClient";
import type { Client } from "@/types/clients/client";
import type { Project } from "@/types/projects/project";

const LINK_RPC = "link_client_portal_user";
const LINK_RETRY_DELAYS_MS = [0, 400, 1200];

function wait(ms: number) {
  return new Promise((resolve) => {
    setTimeout(resolve, ms);
  });
}

/**
 * Finds or links the signed-in user's client profile by matching their login
 * email to `clients.email`. Retries briefly so new sessions can finish establishing.
 */
export async function resolveClientPortalProfile(): Promise<Client | null> {
  for (const delayMs of LINK_RETRY_DELAYS_MS) {
    if (delayMs > 0) {
      await wait(delayMs);
    }

    const { data, error } = await supabase.rpc(LINK_RPC);
    if (error) {
      throw error;
    }
    if (data) {
      return data as Client;
    }
  }

  return null;
}

/** Projects shared with the signed-in client, through the portal RPC (clients never own projects). */
export async function fetchProjectsForClientPortal(clientCompanyName: string): Promise<Project[]> {
  const { data, error } = await supabase.rpc("fetch_client_portal_projects");
  if (error) throw error;

  return ((data ?? []) as Omit<ProjectRow, "project_for_client">[])
    .map((row) => ({ ...mapProject(row), project_for_label: clientCompanyName }))
    .sort(bySortOrder);
}
