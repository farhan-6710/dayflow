import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";
import { isLastProjectOfClient, isOwnClient } from "../lib/clientProjects";

const LAST_PROJECT = "Every client needs at least one project. Add another project for this client first.";

// Every project comes with its client's name. A personal project is for "Myself"
const SELECT_PROJECTS = `
  SELECT p.id, p.user_id, p.name, p.color_hex, p.is_active, p.project_for, p.sort_order, p.created_at, p.updated_at,
    COALESCE(c.company_name, 'Myself') AS project_for_label
  FROM df_projects p LEFT JOIN df_clients c ON c.id = p.project_for`;

// Get one project of the user, or undefined
async function findProject(id, userId) {
  const { rows } = await pool.query(`${SELECT_PROJECTS} WHERE p.id = $1 AND p.user_id = $2`, [id, userId]);
  return rows[0];
}

// Get all projects, or only those of one client with ?client_id=
export async function getProjects(req, res) {
  const { client_id } = req.query;
  const { rows } = await pool.query(
    `${SELECT_PROJECTS} WHERE p.user_id = $1 AND ($2::uuid IS NULL OR p.project_for = $2)
     ORDER BY p.sort_order, p.created_at`,
    [res.locals.userId, client_id],
  );
  res.json(rows);
}

// Get one project, or null when the user has no such project
export async function getProject(req, res) {
  const project = await findProject(req.params.id, res.locals.userId);
  res.json(project ?? null);
}

// Create a project, at the top of the list
export async function createProject(req, res) {
  const { name, color_hex, project_for } = req.body;
  const userId = res.locals.userId;
  if (!isFilled(name)) return res.status(400).json({ error: "Name is required." });
  if (!(await isOwnClient(project_for, userId))) return res.status(404).json({ error: "Client not found." });

  const { rows } = await pool.query(
    `INSERT INTO df_projects (user_id, name, color_hex, project_for, sort_order)
     VALUES ($1, $2, $3, $4, COALESCE((SELECT min(sort_order) FROM df_projects WHERE user_id = $1), 1) - 1)
     RETURNING id`,
    [userId, name.trim(), color_hex, project_for],
  );
  res.status(201).json(await findProject(rows[0].id, userId));
}

// Save the order of the list: the first id gets 1, the next 2, and so on
export async function reorderProjects(req, res) {
  await pool.query(
    `UPDATE df_projects t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
}

// Update a project
export async function updateProject(req, res) {
  const { name, color_hex, project_for } = req.body;
  const userId = res.locals.userId;
  if (!isFilled(name)) return res.status(400).json({ error: "Name is required." });
  if (!(await isOwnClient(project_for, userId))) return res.status(404).json({ error: "Client not found." });
  if (await isLastProjectOfClient(req.params.id, userId, project_for)) return res.status(409).json({ error: LAST_PROJECT });

  await pool.query("UPDATE df_projects SET name = $1, color_hex = $2, project_for = $3 WHERE id = $4 AND user_id = $5", [
    name.trim(), color_hex, project_for, req.params.id, userId,
  ]);
  const project = await findProject(req.params.id, userId);
  if (!project) return res.status(404).json({ error: "Project not found." });
  res.json(project);
}

// Make a project active or inactive
export async function updateProjectStatus(req, res) {
  const userId = res.locals.userId;
  await pool.query("UPDATE df_projects SET is_active = $1 WHERE id = $2 AND user_id = $3", [
    req.body.is_active, req.params.id, userId,
  ]);
  const project = await findProject(req.params.id, userId);
  if (!project) return res.status(404).json({ error: "Project not found." });
  res.json(project);
}

// Delete a project
export async function deleteProject(req, res) {
  if (await isLastProjectOfClient(req.params.id, res.locals.userId)) return res.status(409).json({ error: LAST_PROJECT });
  const { rows } = await pool.query("DELETE FROM df_projects WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Project not found." });
  res.json({ success: true });
}
