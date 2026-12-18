import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, user_id, notification_type, title, message, status, related_id, created_at";

// Get the unread notifications, newest first
router.get("/", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_notifications WHERE user_id = $1 AND status = 'unread' ORDER BY created_at DESC`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Count the unread notifications
router.get("/count", async (_req, res) => {
  const { rows } = await pool.query(
    "SELECT count(*)::int AS count FROM df_notifications WHERE user_id = $1 AND status = 'unread'",
    [res.locals.userId],
  );
  res.json(rows[0]);
});

// Check if a reminder already made a notification between two times (?reminder_id=&from=&to=)
router.get("/reminder-sent", async (req, res) => {
  const { reminder_id, from, to } = req.query;
  const { rows } = await pool.query(
    `SELECT EXISTS (
       SELECT 1 FROM df_notifications
       WHERE user_id = $1 AND related_id = $2 AND notification_type = 'reminder' AND created_at BETWEEN $3 AND $4
     ) AS sent`,
    [res.locals.userId, reminder_id, from, to],
  );
  res.json(rows[0]);
});

// Create a notification
router.post("/", async (req, res) => {
  const { notification_type, title, message, related_id } = req.body ?? {};
  if (!isFilled(title) || !isFilled(message)) {
    return res.status(400).json({ error: "Title and message are required." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_notifications (user_id, notification_type, title, message, related_id)
     VALUES ($1, $2, $3, $4, $5) RETURNING ${COLUMNS}`,
    [res.locals.userId, notification_type, title.trim(), message.trim(), related_id],
  );
  res.status(201).json(rows[0]);
});

// Mark a notification as read
router.patch("/:id", async (req, res) => {
  const { rows } = await pool.query(
    `UPDATE df_notifications SET status = 'read' WHERE id = $1 AND user_id = $2 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Notification not found." });
  res.json(rows[0]);
});

export default router;
