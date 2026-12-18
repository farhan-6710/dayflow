import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS =
  "id, user_id, title, description, status, priority, due_date, due_time, sort_order, created_at, updated_at";

// Get all tasks
router.get("/", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_tasks WHERE user_id = $1
     ORDER BY due_date NULLS LAST, sort_order, created_at DESC`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Create a task, at the top of its day. The other tasks keep their number, so their updated_at stays the same
router.post("/", async (req, res) => {
  const { title, description, status, priority, due_date, due_time } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `INSERT INTO df_tasks (user_id, title, description, status, priority, due_date, due_time, sort_order)
     VALUES ($1, $2, $3, $4, $5, $6, $7,
       COALESCE((SELECT min(sort_order) FROM df_tasks
                 WHERE user_id = $1 AND due_date IS NOT DISTINCT FROM $6::date), 1) - 1)
     RETURNING ${COLUMNS}`,
    [res.locals.userId, title.trim(), description, status, priority, due_date, due_time],
  );
  res.status(201).json(rows[0]);
});

// Save the order of the list: the first id gets 1, the next 2, and so on
router.put("/order", async (req, res) => {
  await pool.query(
    `UPDATE df_tasks t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body?.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
});

// Update a task
router.put("/:id", async (req, res) => {
  const { title, description, status, priority, due_date, due_time } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `UPDATE df_tasks
     SET title = $1, description = $2, status = $3, priority = $4, due_date = $5, due_time = $6
     WHERE id = $7 AND user_id = $8 RETURNING ${COLUMNS}`,
    [title.trim(), description, status, priority, due_date, due_time, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json(rows[0]);
});

// Delete a task
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_tasks WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json({ success: true });
});

export default router;
