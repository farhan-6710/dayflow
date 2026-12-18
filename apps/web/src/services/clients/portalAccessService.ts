import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";

/** Saves only while the client still has the email that was confirmed, so access never goes to another address. */
export async function givePortalAccess(clientId: string, email: string): Promise<void> {
  const { error } = await supabase
    .from(DB.CLIENTS.TABLE)
    .update({ portal_enabled: true })
    .eq("id", clientId)
    .eq("email", email)
    .select("id")
    .single();
  if (error) throw error;
}

export async function removePortalAccess(clientId: string): Promise<void> {
  const { error } = await supabase
    .from(DB.CLIENTS.TABLE)
    .update({ portal_enabled: false })
    .eq("id", clientId)
    .select("id")
    .single();
  if (error) throw error;
}
