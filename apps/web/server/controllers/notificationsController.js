import { pool } from "../lib/db";

const COLUMNS = "id, user_id, notification_type, title, message, status, related_id, created_at";

// Get the unread notifications, newest first
export async function getNotifications(_req, res) {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_notifications WHERE user_id = $1 AND status = 'unread' ORDER BY created_at DESC`,
    [res.locals.userId],
  );
  res.json(rows);
}

// Get how many notifications are unread, for the bell
export async function getUnreadNotifications(_req, res) {
  const { rows } = await pool.query(
    "SELECT count(*)::int AS unread_notifications FROM df_notifications WHERE user_id = $1 AND status = 'unread'",
    [res.locals.userId],
  );
  res.json(rows[0]);
}

// Mark a notification as read
export async function markNotificationRead(req, res) {
  const { rows } = await pool.query(
    `UPDATE df_notifications SET status = 'read' WHERE id = $1 AND user_id = $2 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Notification not found." });
  res.json(rows[0]);
}
