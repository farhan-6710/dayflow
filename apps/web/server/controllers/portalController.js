import { pool } from "../lib/db";
import { SHARED_PROJECTS } from "../lib/projectAccess";
import { findActivities } from "./activitiesController";

// Connect the user to every client that has their confirmed email and portal access on.
// Nobody becomes their own client. Answers if this user is someone's client
export async function checkPortalAccess(_req, res) {
  await pool.query(
    `UPDATE df_clients c SET auth_user_id = u.id
     FROM auth.users u
     WHERE u.id = $1 AND u.email_confirmed_at IS NOT NULL AND lower(u.email) = c.email
       AND c.owner_user_id <> u.id AND c.auth_user_id IS NULL AND c.is_active AND c.portal_enabled`,
    [res.locals.userId],
  );
  const { rows } = await pool.query(
    `SELECT EXISTS (
       SELECT 1 FROM df_clients WHERE auth_user_id = $1 AND is_active AND portal_enabled
     ) AS has_portal_access`,
    [res.locals.userId],
  );
  res.json(rows[0]);
}

// Get the projects shared with this client, with the freelancer's name
export async function getPortalProjects(_req, res) {
  const { rows } = await pool.query(
    `SELECT p.id, p.name, p.color_hex, COALESCE(NULLIF(trim(f.display_name), ''), 'Your freelancer') AS provider_name
     FROM df_projects p JOIN df_profiles f ON f.id = p.user_id
     WHERE p.id IN (${SHARED_PROJECTS}) ORDER BY p.name`,
    [res.locals.userId],
  );
  res.json(rows);
}

// Get every activity on the shared projects
export async function getPortalActivities(_req, res) {
  res.json(await findActivities(`a.project_id IN (${SHARED_PROJECTS})`, [res.locals.userId]));
}

// Get the freelancer's tasks on the shared projects, or on one of them (?project_id=). The client only reads them
export async function getPortalTasks(req, res) {
  const { rows } = await pool.query(
    `SELECT t.id, t.project_id, t.title, t.description, t.status, t.priority, t.due_date, t.due_time,
       p.name AS project_name
     FROM df_tasks t JOIN df_projects p ON p.id = t.project_id
     WHERE t.project_id IN (${SHARED_PROJECTS}) AND ($2::uuid IS NULL OR t.project_id = $2)
     ORDER BY t.due_date NULLS LAST, t.sort_order`,
    [res.locals.userId, req.query.project_id],
  );
  res.json(rows);
}
