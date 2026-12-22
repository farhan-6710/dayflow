import { pool } from "../lib/db";
import { OWN_PROJECTS, SHARED_PROJECTS } from "../lib/projectAccess";

// Get the tasks and meetings that match, each with its project's name and client.
// `where` is always SQL written in our code, never text from the request
export async function findActivities(where, params) {
  const [tasks, meetings] = await Promise.all([
    pool.query(
      `SELECT a.*, p.name AS project_name, p.project_for AS client_id FROM df_activity_tasks a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} ORDER BY a.created_at DESC`,
      params,
    ),
    pool.query(
      `SELECT a.*, p.name AS project_name, p.project_for AS client_id FROM df_activity_meetings a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} ORDER BY a.from_date`,
      params,
    ),
  ]);
  return { tasks: tasks.rows, meetings: meetings.rows };
}

// Get the activities of one project (?project_id=, for its freelancer or client), one client (?client_id=),
// or, without either, of all the user's own projects (for My Calendar)
export async function getActivities(req, res) {
  const { project_id, client_id } = req.query;
  const userId = res.locals.userId;

  if (project_id) {
    const canSee = `(a.project_id IN (${OWN_PROJECTS}) OR a.project_id IN (${SHARED_PROJECTS}))`;
    return res.json(await findActivities(`a.project_id = $2 AND ${canSee}`, [userId, project_id]));
  }
  if (client_id) {
    return res.json(await findActivities("p.user_id = $1 AND p.project_for = $2", [userId, client_id]));
  }
  res.json(await findActivities(`a.project_id IN (${OWN_PROJECTS})`, [userId]));
}

// Count the open activities on the user's own projects
export async function getOpenActivitiesCount(_req, res) {
  const { rows } = await pool.query(
    `SELECT
       (SELECT count(*)::int FROM df_activity_tasks WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS tasks,
       (SELECT count(*)::int FROM df_activity_meetings WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS meetings`,
    [res.locals.userId],
  );
  res.json(rows[0]);
}
