import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";

const COLUMNS =
  "id, user_id, title, description, reminder_time, days_of_week, remind_on, is_disabled, disabled_until, created_at";

// Why this reminder can't be saved, or null when it can. The form shows this text in a toast
function findProblem({ title, reminder_time, days_of_week, remind_on }) {
  if (!isFilled(title) || !isFilled(reminder_time)) return "Title and time are required.";
  if (!remind_on && !days_of_week?.length) return "Choose a date, or at least one day.";
  return null;
}

// Get all reminders
export async function getReminders(_req, res) {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_reminders WHERE user_id = $1 ORDER BY created_at`,
    [res.locals.userId],
  );
  res.json(rows);
}

// Create a reminder
export async function createReminder(req, res) {
  const { title, description, reminder_time, days_of_week, remind_on, is_disabled, disabled_until } = req.body;
  const problem = findProblem(req.body);
  if (problem) return res.status(400).json({ error: problem });

  const { rows } = await pool.query(
    `INSERT INTO df_reminders (user_id, title, description, reminder_time, days_of_week, remind_on, is_disabled, disabled_until)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING ${COLUMNS}`,
    [res.locals.userId, title.trim(), description, reminder_time, remind_on ? [] : days_of_week, remind_on, is_disabled, disabled_until],
  );
  res.status(201).json(rows[0]);
}

// Update a reminder
export async function updateReminder(req, res) {
  const { title, description, reminder_time, days_of_week, remind_on, is_disabled, disabled_until } = req.body;
  const problem = findProblem(req.body);
  if (problem) return res.status(400).json({ error: problem });

  const { rows } = await pool.query(
    `UPDATE df_reminders
     SET title = $1, description = $2, reminder_time = $3, days_of_week = $4, remind_on = $5, is_disabled = $6, disabled_until = $7
     WHERE id = $8 AND user_id = $9 RETURNING ${COLUMNS}`,
    [title.trim(), description, reminder_time, remind_on ? [] : days_of_week, remind_on, is_disabled, disabled_until, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Reminder not found." });
  res.json(rows[0]);
}

// Delete a reminder
export async function deleteReminder(req, res) {
  const { rows } = await pool.query("DELETE FROM df_reminders WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Reminder not found." });
  res.json({ success: true });
}
