import { pool } from "../lib/db";
import { OWN_PROJECTS, SHARED_PROJECTS } from "../lib/projectAccess";

// Get the tasks and meetings that match, each with its project's name and client.
// `where` is always SQL written in our code, never text from the request.
// `from` and `to` keep only what is due, or starts, on those days
export async function findActivities(where, params, { from, to } = {}) {
  const [first, last] = [`$${params.length + 1}::date`, `$${params.length + 2}::date`];
  const isOnDays = (date) => `(${first} IS NULL OR ${date} >= ${first}) AND (${last} IS NULL OR ${date} <= ${last})`;
  const values = [...params, from, to];

  const [tasks, meetings] = await Promise.all([
    pool.query(
      `SELECT a.*, p.name AS project_name, p.project_for AS client_id FROM df_activity_tasks a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} AND ${isOnDays("a.eta_date")} ORDER BY a.created_at DESC`,
      values,
    ),
    pool.query(
      `SELECT a.*, p.name AS project_name, p.project_for AS client_id FROM df_activity_meetings a JOIN df_projects p ON p.id = a.project_id
       WHERE ${where} AND ${isOnDays("a.from_date")} ORDER BY a.from_date`,
      values,
    ),
  ]);
  return { tasks: tasks.rows, meetings: meetings.rows };
}

// Get the activities of one project (?project_id=, for its freelancer or client), one client (?client_id=),
// or, without either, of all the user's own projects. My Calendar asks for its days with ?from= and ?to=
export async function getActivities(req, res) {
  const { project_id, client_id, from, to } = req.query;
  const userId = res.locals.userId;

  if (project_id) {
    const canSee = `(a.project_id IN (${OWN_PROJECTS}) OR a.project_id IN (${SHARED_PROJECTS}))`;
    return res.json(await findActivities(`a.project_id = $2 AND ${canSee}`, [userId, project_id], { from, to }));
  }
  if (client_id) {
    return res.json(await findActivities("p.user_id = $1 AND p.project_for = $2", [userId, client_id], { from, to }));
  }
  res.json(await findActivities(`a.project_id IN (${OWN_PROJECTS})`, [userId], { from, to }));
}
