import { DB } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";
import type { UserSettings } from "@/types/settings/userSettings";

/** The settings are columns of the user's profile. */
export async function fetchUserSettings(userId: string): Promise<UserSettings> {
  const { data, error } = await supabase
    .from(DB.PROFILES.TABLE)
    .select(DB.PROFILES.SETTINGS_SELECT)
    .eq("id", userId)
    .single();

  if (error) throw error;
  return data as UserSettings;
}

export async function saveUserSettings(userId: string, settings: UserSettings): Promise<UserSettings> {
  const { data, error } = await supabase
    .from(DB.PROFILES.TABLE)
    .update(settings)
    .eq("id", userId)
    .select(DB.PROFILES.SETTINGS_SELECT)
    .single();

  if (error) throw error;
  return data as UserSettings;
}
