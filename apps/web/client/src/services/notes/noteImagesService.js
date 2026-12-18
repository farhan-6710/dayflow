import { supabase } from "@/services/supabase/supabaseClient";

// The public Supabase Storage bucket from migration 006. Files sit under `<user id>/`
const NOTE_IMAGES_BUCKET = "note-images";

/** Uploads an image into the user's own folder of the note images bucket and returns its public link. */
export async function uploadNoteImage(userId, file) {
  const extension = file.type.split("/")[1] ?? "png";
  const path = `${userId}/${crypto.randomUUID()}.${extension}`;
  const bucket = supabase.storage.from(NOTE_IMAGES_BUCKET);
  const { error } = await bucket.upload(path, file, { contentType: file.type });

  if (error) throw error;
  return bucket.getPublicUrl(path).data.publicUrl;
}
