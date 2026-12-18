import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, user_id, title, description, status, sort_order, created_at";

// Get all todos
router.get("/", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_todos WHERE user_id = $1 ORDER BY sort_order, created_at`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Create a todo, at the top of the list
router.post("/", async (req, res) => {
  const { title, description } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `INSERT INTO df_todos (user_id, title, description, sort_order)
     VALUES ($1, $2, $3, COALESCE((SELECT min(sort_order) FROM df_todos WHERE user_id = $1), 1) - 1)
     RETURNING ${COLUMNS}`,
    [res.locals.userId, title.trim(), description],
  );
  res.status(201).json(rows[0]);
});

// Save the order of the list: the first id gets 1, the next 2, and so on
router.put("/order", async (req, res) => {
  await pool.query(
    `UPDATE df_todos t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body?.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
});

// Update a todo
router.put("/:id", async (req, res) => {
  const { title, description } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `UPDATE df_todos SET title = $1, description = $2 WHERE id = $3 AND user_id = $4 RETURNING ${COLUMNS}`,
    [title.trim(), description, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Todo not found." });
  res.json(rows[0]);
});

// Tick or untick a todo
router.patch("/:id", async (req, res) => {
  const { rows } = await pool.query(
    `UPDATE df_todos SET status = $1 WHERE id = $2 AND user_id = $3 RETURNING ${COLUMNS}`,
    [req.body?.status, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Todo not found." });
  res.json(rows[0]);
});

// Delete a todo
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_todos WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Todo not found." });
  res.json({ success: true });
});

export default router;
