import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";
import { canAddActivity, CAN_CHANGE_ACTIVITY } from "../projectAccess";

const router = Router();

// Create a call on a project
router.post("/", async (req, res) => {
  const { project_id, raised_by, title, description, status, start_date, start_time, duration_minutes } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(duration_minutes > 0)) return res.status(400).json({ error: "Call duration must be greater than zero." });
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_activity_calls (project_id, raised_by, title, description, status, start_date, start_time, duration_minutes)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING *`,
    [project_id, raised_by, title.trim(), description, status, start_date, start_time, duration_minutes],
  );
  res.status(201).json(rows[0]);
});

// Update a call
router.put("/:id", async (req, res) => {
  const { title, description, status, start_date, start_time, duration_minutes } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(duration_minutes > 0)) return res.status(400).json({ error: "Call duration must be greater than zero." });

  const { rows } = await pool.query(
    `UPDATE df_activity_calls
     SET title = $3, description = $4, status = $5, start_date = $6, start_time = $7, duration_minutes = $8
     WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, title.trim(), description, status, start_date, start_time, duration_minutes],
  );
  if (!rows.length) return res.status(404).json({ error: "Call not found." });
  res.json(rows[0]);
});

// Change only the status of a call
router.patch("/:id", async (req, res) => {
  const { rows } = await pool.query(
    `UPDATE df_activity_calls SET status = $3 WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, req.body?.status],
  );
  if (!rows.length) return res.status(404).json({ error: "Call not found." });
  res.json(rows[0]);
});

// Delete a call
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query(
    `DELETE FROM df_activity_calls WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING id`,
    [res.locals.userId, req.params.id],
  );
  if (!rows.length) return res.status(404).json({ error: "Call not found." });
  res.json({ success: true });
});

export default router;
