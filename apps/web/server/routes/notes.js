import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, user_id, project_id, title, body, category, sort_order, created_at, updated_at";

// Get all notes, or only those of one project with ?project_id=
router.get("/", async (req, res) => {
  const { project_id } = req.query;
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_notes WHERE user_id = $1 AND ($2::uuid IS NULL OR project_id = $2)
     ORDER BY sort_order, updated_at DESC`,
    [res.locals.userId, project_id],
  );
  res.json(rows);
});

// Get one note, or null when the user has no such note
router.get("/:id", async (req, res) => {
  const { rows } = await pool.query(`SELECT ${COLUMNS} FROM df_notes WHERE id = $1 AND user_id = $2`, [
    req.params.id,
    res.locals.userId,
  ]);
  res.json(rows[0] ?? null);
});

// Create a note in a project, at the top of its list
router.post("/", async (req, res) => {
  const { project_id, title, body, category } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  // Inserts nothing when the project is not the user's own
  const { rows } = await pool.query(
    `INSERT INTO df_notes (user_id, project_id, title, body, category, sort_order)
     SELECT $1, p.id, $3, $4, $5,
       COALESCE((SELECT min(sort_order) FROM df_notes WHERE project_id = p.id), 1) - 1
     FROM df_projects p WHERE p.id = $2 AND p.user_id = $1
     RETURNING ${COLUMNS}`,
    [res.locals.userId, project_id, title.trim(), body, category],
  );
  if (!rows.length) return res.status(404).json({ error: "Project not found." });
  res.status(201).json(rows[0]);
});

// Save the order of the list: the first id gets 1, the next 2, and so on
router.put("/order", async (req, res) => {
  await pool.query(
    `UPDATE df_notes t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body?.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
});

// Update a note
router.put("/:id", async (req, res) => {
  const { title, body, category } = req.body ?? {};
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `UPDATE df_notes SET title = $1, body = $2, category = $3 WHERE id = $4 AND user_id = $5 RETURNING ${COLUMNS}`,
    [title.trim(), body, category, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Note not found." });
  res.json(rows[0]);
});

// Delete a note
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_notes WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Note not found." });
  res.json({ success: true });
});

export default router;
