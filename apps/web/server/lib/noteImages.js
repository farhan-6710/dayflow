import { pool } from "./db";
import { callSupabase } from "./supabase";

// The public Storage bucket from 004_note_images.sql
export const BUCKET = "note-images";

// The most files Storage deletes in one request
const DELETE_LIMIT = 1000;

// Delete every image in the user's own folder
export async function deleteNoteImages(userId, token) {
  while (true) {
    const { rows } = await pool.query(
      "SELECT name FROM storage.objects WHERE bucket_id = $1 AND (storage.foldername(name))[1] = $2 LIMIT $3",
      [BUCKET, userId, DELETE_LIMIT],
    );
    if (!rows.length) return;

    // Storage answers the files it deleted, and leaves out the ones the access rules protect
    const body = JSON.stringify({ prefixes: rows.map((row) => row.name) });
    const answer = await callSupabase(`/storage/v1/object/${BUCKET}`, { method: "DELETE", token, body });
    const deleted = await answer.json();
    if (!deleted.length) throw new Error("Storage deleted none of the note images. Check the rules in 004_note_images.sql");
  }
}
