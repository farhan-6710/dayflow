import { pool } from "../lib/db";
import { callSupabase } from "../lib/supabase";

const COLUMNS = "id, display_name, avatar_url";
const SETTINGS = "page_transitions, in_app_reminders, email_updates, desktop_alerts, weekly_digest";

// Get the signed-in user's profile
export async function getProfile(_req, res) {
  const { rows } = await pool.query(`SELECT ${COLUMNS} FROM df_profiles WHERE id = $1`, [res.locals.userId]);
  if (!rows.length) return res.status(404).json({ error: "Profile not found." });
  res.json(rows[0]);
}

// Update the name and picture
export async function updateProfile(req, res) {
  const { display_name, avatar_url } = req.body;
  const { rows } = await pool.query(
    `UPDATE df_profiles SET display_name = $1, avatar_url = $2 WHERE id = $3 RETURNING ${COLUMNS}`,
    [display_name, avatar_url, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Profile not found." });

  // Keep the name on the login the same. The profile is already saved, so a failure is only logged
  if (display_name) {
    const body = JSON.stringify({ data: { full_name: display_name } });
    await callSupabase("/auth/v1/user", { method: "PUT", token: res.locals.token, body }).catch(console.error);
  }
  res.json(rows[0]);
}

// Get the on/off settings
export async function getSettings(_req, res) {
  const { rows } = await pool.query(`SELECT ${SETTINGS} FROM df_profiles WHERE id = $1`, [res.locals.userId]);
  if (!rows.length) return res.status(404).json({ error: "Profile not found." });
  res.json(rows[0]);
}

// Update the on/off settings
export async function updateSettings(req, res) {
  const { page_transitions, in_app_reminders, email_updates, desktop_alerts, weekly_digest } = req.body;
  const { rows } = await pool.query(
    `UPDATE df_profiles
     SET page_transitions = $1, in_app_reminders = $2, email_updates = $3, desktop_alerts = $4, weekly_digest = $5
     WHERE id = $6 RETURNING ${SETTINGS}`,
    [page_transitions, in_app_reminders, email_updates, desktop_alerts, weekly_digest, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Profile not found." });
  res.json(rows[0]);
}
