import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS =
  "id, user_id, title, description, reminder_time, days_of_week, is_disabled, disabled_until, created_at";

// Get all reminders
router.get("/", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_reminders WHERE user_id = $1 ORDER BY created_at`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Create a reminder
router.post("/", async (req, res) => {
  const { title, description, reminder_time, days_of_week, is_disabled, disabled_until } = req.body ?? {};
  if (!isFilled(title) || !isFilled(reminder_time)) {
    return res.status(400).json({ error: "Title and time are required." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_reminders (user_id, title, description, reminder_time, days_of_week, is_disabled, disabled_until)
     VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING ${COLUMNS}`,
    [res.locals.userId, title.trim(), description, reminder_time, days_of_week, is_disabled, disabled_until],
  );
  res.status(201).json(rows[0]);
});

// Update a reminder
router.put("/:id", async (req, res) => {
  const { title, description, reminder_time, days_of_week, is_disabled, disabled_until } = req.body ?? {};
  if (!isFilled(title) || !isFilled(reminder_time)) {
    return res.status(400).json({ error: "Title and time are required." });
  }

  const { rows } = await pool.query(
    `UPDATE df_reminders
     SET title = $1, description = $2, reminder_time = $3, days_of_week = $4, is_disabled = $5, disabled_until = $6
     WHERE id = $7 AND user_id = $8 RETURNING ${COLUMNS}`,
    [title.trim(), description, reminder_time, days_of_week, is_disabled, disabled_until, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Reminder not found." });
  res.json(rows[0]);
});

// Delete a reminder
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_reminders WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Reminder not found." });
  res.json({ success: true });
});

export default router;
