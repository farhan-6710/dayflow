import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";
import { canAddActivity, CAN_CHANGE_ACTIVITY } from "../lib/projectAccess";

// Create a task on a project
export async function createActivityTask(req, res) {
  const { project_id, raised_by, title, description, status, priority, eta_date, eta_time } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_activity_tasks (project_id, raised_by, title, description, status, priority, eta_date, eta_time)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING *`,
    [project_id, raised_by, title.trim(), description, status, priority, eta_date, eta_time],
  );
  res.status(201).json(rows[0]);
}

// Update a task
export async function updateActivityTask(req, res) {
  const { title, description, status, priority, eta_date, eta_time } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `UPDATE df_activity_tasks
     SET title = $3, description = $4, status = $5, priority = $6, eta_date = $7, eta_time = $8
     WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, title.trim(), description, status, priority, eta_date, eta_time],
  );
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json(rows[0]);
}

// Change only the status of a task
export async function updateActivityTaskStatus(req, res) {
  const { rows } = await pool.query(
    `UPDATE df_activity_tasks SET status = $3 WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, req.body.status],
  );
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json(rows[0]);
}

// Delete a task
export async function deleteActivityTask(req, res) {
  const { rows } = await pool.query(
    `DELETE FROM df_activity_tasks WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING id`,
    [res.locals.userId, req.params.id],
  );
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json({ success: true });
}
