import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, project_id, user_id, url, label, created_at";

// Get the links of one project (?project_id=), newest first
router.get("/", async (req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_project_links WHERE user_id = $1 AND project_id = $2 ORDER BY created_at DESC`,
    [res.locals.userId, req.query.project_id],
  );
  res.json(rows);
});

// Add a link to a project
router.post("/", async (req, res) => {
  const { project_id, url, label } = req.body ?? {};
  if (!isFilled(url)) return res.status(400).json({ error: "Link is required." });

  // Inserts nothing when the project is not the user's own
  const { rows } = await pool.query(
    `INSERT INTO df_project_links (user_id, project_id, url, label)
     SELECT $1, id, $3, $4 FROM df_projects WHERE id = $2 AND user_id = $1 RETURNING ${COLUMNS}`,
    [res.locals.userId, project_id, url.trim(), label],
  );
  if (!rows.length) return res.status(404).json({ error: "Project not found." });
  res.status(201).json(rows[0]);
});

// Update a link
router.put("/:id", async (req, res) => {
  const { url, label } = req.body ?? {};
  if (!isFilled(url)) return res.status(400).json({ error: "Link is required." });

  const { rows } = await pool.query(
    `UPDATE df_project_links SET url = $1, label = $2 WHERE id = $3 AND user_id = $4 RETURNING ${COLUMNS}`,
    [url.trim(), label, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Link not found." });
  res.json(rows[0]);
});

// Delete a link
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_project_links WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Link not found." });
  res.json({ success: true });
});

export default router;
