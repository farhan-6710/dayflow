import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";

export async function fetchClientChatMessages(clientId: string): Promise<ClientChatMessage[]> {
  const { data, error } = await supabase
    .from(DB.CLIENT_MESSAGES.TABLE)
    .select(DB.CLIENT_MESSAGES.SELECT)
    .eq("client_id", clientId)
    .order("created_at", { ascending: true });

  if (error) throw error;
  return (data ?? []) as ClientChatMessage[];
}

export async function createClientChatMessage(clientId: string, body: string): Promise<void> {
  const { error } = await supabase.from(DB.CLIENT_MESSAGES.TABLE).insert({ client_id: clientId, body: body.trim() });
  if (error) throw error;
}

export async function updateClientChatMessage(messageId: string, body: string): Promise<void> {
  const { error } = await supabase
    .from(DB.CLIENT_MESSAGES.TABLE)
    .update({ body: body.trim() })
    .eq("id", messageId)
    .select("id")
    .single();
  if (error) throw error;
}

export async function deleteClientChatMessage(messageId: string): Promise<void> {
  const { error } = await supabase.from(DB.CLIENT_MESSAGES.TABLE).delete().eq("id", messageId);
  if (error) throw error;
}
