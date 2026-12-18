import { Router } from "express";

import { pool } from "../db";
import { SHARED_PROJECTS } from "../projectAccess";
import { getActivities } from "./activities";

const router = Router();

// Connect the user to every client that has their confirmed email and portal access on.
// Answers if this user is someone's client
router.post("/link", async (_req, res) => {
  await pool.query(
    `UPDATE df_clients c SET auth_user_id = u.id
     FROM auth.users u
     WHERE u.id = $1 AND u.email_confirmed_at IS NOT NULL AND lower(u.email) = c.email
       AND c.auth_user_id IS NULL AND c.is_active AND c.portal_enabled`,
    [res.locals.userId],
  );
  const { rows } = await pool.query(
    `SELECT EXISTS (
       SELECT 1 FROM df_clients WHERE auth_user_id = $1 AND is_active AND portal_enabled
     ) AS is_client`,
    [res.locals.userId],
  );
  res.json(rows[0]);
});

// Get the projects shared with this client, with the freelancer's name
router.get("/projects", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT p.id, p.name, p.color_hex, COALESCE(NULLIF(trim(f.display_name), ''), 'Your freelancer') AS provider_name
     FROM df_projects p JOIN df_profiles f ON f.id = p.user_id
     WHERE p.id IN (${SHARED_PROJECTS}) ORDER BY p.name`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Get every activity on the shared projects
router.get("/activities", async (_req, res) => {
  res.json(await getActivities(`a.project_id IN (${SHARED_PROJECTS})`, [res.locals.userId]));
});

export default router;
