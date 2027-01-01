import { randomUUID } from "node:crypto";

import { callSupabase, SUPABASE_URL } from "../lib/supabase";

// The public Storage bucket from 004_note_images.sql
const BUCKET = "note-images";

// Save an image in the user's own folder and give its public link. The body is the file itself
export async function createNoteImage(req, res) {
  if (!Buffer.isBuffer(req.body)) return res.status(400).json({ error: "Choose a PNG, JPEG, GIF or WebP image." });

  const type = req.headers["content-type"];
  const path = `${BUCKET}/${res.locals.userId}/${randomUUID()}.${type.split("/")[1]}`;
  await callSupabase(`/storage/v1/object/${path}`, { token: res.locals.token, type, body: req.body });
  res.status(201).json({ url: `${SUPABASE_URL}/storage/v1/object/public/${path}` });
}
