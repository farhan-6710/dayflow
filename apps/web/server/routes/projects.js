import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

// Every project comes with its client's name. A personal project is for "Myself"
const SELECT_PROJECTS = `
  SELECT p.id, p.user_id, p.name, p.color_hex, p.is_active, p.project_for, p.sort_order, p.created_at, p.updated_at,
    COALESCE(c.company_name, 'Myself') AS project_for_label
  FROM df_projects p LEFT JOIN df_clients c ON c.id = p.project_for`;

// Get one project of the user, or undefined
async function getProject(id, userId) {
  const { rows } = await pool.query(`${SELECT_PROJECTS} WHERE p.id = $1 AND p.user_id = $2`, [id, userId]);
  return rows[0];
}

// A project is personal (null) or for one of the user's own clients
async function isOwnClient(clientId, userId) {
  if (!clientId) return true;
  const { rows } = await pool.query("SELECT 1 FROM df_clients WHERE id = $1 AND owner_user_id = $2", [clientId, userId]);
  return rows.length > 0;
}

// Get all projects, or only those of one client with ?client_id=
router.get("/", async (req, res) => {
  const { client_id } = req.query;
  const { rows } = await pool.query(
    `${SELECT_PROJECTS} WHERE p.user_id = $1 AND ($2::uuid IS NULL OR p.project_for = $2)
     ORDER BY p.sort_order, p.created_at`,
    [res.locals.userId, client_id],
  );
  res.json(rows);
});

// Get one project, or null when the user has no such project
router.get("/:id", async (req, res) => {
  const project = await getProject(req.params.id, res.locals.userId);
  res.json(project ?? null);
});

// Create a project, at the top of the list
router.post("/", async (req, res) => {
  const { name, color_hex, project_for } = req.body ?? {};
  const userId = res.locals.userId;
  if (!isFilled(name)) return res.status(400).json({ error: "Name is required." });
  if (!(await isOwnClient(project_for, userId))) return res.status(404).json({ error: "Client not found." });

  const { rows } = await pool.query(
    `INSERT INTO df_projects (user_id, name, color_hex, project_for, sort_order)
     VALUES ($1, $2, $3, $4, COALESCE((SELECT min(sort_order) FROM df_projects WHERE user_id = $1), 1) - 1)
     RETURNING id`,
    [userId, name.trim(), color_hex, project_for],
  );
  res.status(201).json(await getProject(rows[0].id, userId));
});

// Save the order of the list: the first id gets 1, the next 2, and so on
router.put("/order", async (req, res) => {
  await pool.query(
    `UPDATE df_projects t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body?.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
});

// Update a project
router.put("/:id", async (req, res) => {
  const { name, color_hex, project_for } = req.body ?? {};
  const userId = res.locals.userId;
  if (!isFilled(name)) return res.status(400).json({ error: "Name is required." });
  if (!(await isOwnClient(project_for, userId))) return res.status(404).json({ error: "Client not found." });

  await pool.query("UPDATE df_projects SET name = $1, color_hex = $2, project_for = $3 WHERE id = $4 AND user_id = $5", [
    name.trim(), color_hex, project_for, req.params.id, userId,
  ]);
  const project = await getProject(req.params.id, userId);
  if (!project) return res.status(404).json({ error: "Project not found." });
  res.json(project);
});

// Make a project active or inactive
router.patch("/:id", async (req, res) => {
  const userId = res.locals.userId;
  await pool.query("UPDATE df_projects SET is_active = $1 WHERE id = $2 AND user_id = $3", [
    req.body?.is_active, req.params.id, userId,
  ]);
  const project = await getProject(req.params.id, userId);
  if (!project) return res.status(404).json({ error: "Project not found." });
  res.json(project);
});

// Delete a project
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_projects WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Project not found." });
  res.json({ success: true });
});

export default router;
