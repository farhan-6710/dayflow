import { STORAGE } from "@/services/supabase/db";
import { supabase } from "@/services/supabase/supabaseClient";

/** Uploads an image into the user's own folder of the note images bucket and returns its public link. */
export async function uploadNoteImage(userId: string, file: File): Promise<string> {
  const extension = file.type.split("/")[1] ?? "png";
  const path = `${userId}/${crypto.randomUUID()}.${extension}`;
  const bucket = supabase.storage.from(STORAGE.NOTE_IMAGES);
  const { error } = await bucket.upload(path, file, { contentType: file.type });

  if (error) throw error;
  return bucket.getPublicUrl(path).data.publicUrl;
}
