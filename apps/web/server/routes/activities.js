import { Router } from "express";

import { pool } from "../db";
import { OWN_PROJECTS, SHARED_PROJECTS } from "../projectAccess";

const router = Router();

// Get the tasks, meetings and calls that match, each with its project's name.
// `where` is always SQL written in our code, never text from the request
export async function getActivities(where, params) {
  const [tasks, meetings, calls] = await Promise.all([
    pool.query(
      `SELECT a.*, p.name AS project_name FROM df_activity_tasks a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} ORDER BY a.created_at DESC`,
      params,
    ),
    pool.query(
      `SELECT a.*, p.name AS project_name FROM df_activity_meetings a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} ORDER BY a.from_date`,
      params,
    ),
    pool.query(
      `SELECT a.*, p.name AS project_name FROM df_activity_calls a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} ORDER BY a.start_date`,
      params,
    ),
  ]);
  return { tasks: tasks.rows, meetings: meetings.rows, calls: calls.rows };
}

// Get the activities of one project (?project_id=, for its freelancer or client) or one client (?client_id=)
router.get("/", async (req, res) => {
  const { project_id, client_id } = req.query;
  const userId = res.locals.userId;

  if (project_id) {
    const canSee = `(a.project_id IN (${OWN_PROJECTS}) OR a.project_id IN (${SHARED_PROJECTS}))`;
    return res.json(await getActivities(`a.project_id = $2 AND ${canSee}`, [userId, project_id]));
  }
  if (client_id) {
    return res.json(await getActivities("p.user_id = $1 AND p.project_for = $2", [userId, client_id]));
  }
  res.status(400).json({ error: "project_id or client_id is required." });
});

// Count the open activities on the user's own projects
router.get("/open-count", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT
       (SELECT count(*)::int FROM df_activity_tasks WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS tasks,
       (SELECT count(*)::int FROM df_activity_meetings WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS meetings,
       (SELECT count(*)::int FROM df_activity_calls WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS calls`,
    [res.locals.userId],
  );
  res.json(rows[0]);
});

export default router;
