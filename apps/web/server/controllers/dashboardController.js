import { pool } from "../lib/db";
import { OWN_PROJECTS } from "../lib/projectAccess";

// What the dashboard on web shows. Every key is the label on the screen

// How many of these rows have their date in the last 7 days, minus how many have it in the 7 days before that
const vsLastWeek = (rows, date) => `(
  count(*) FILTER (WHERE ${rows} AND today - ${date} BETWEEN 0 AND 6)
  - count(*) FILTER (WHERE ${rows} AND today - ${date} BETWEEN 7 AND 13))::int`;

// Get the numbers on the dashboard's cards. With ?from= and ?to=, only for what was created on those days.
// "vs last week" always compares the last two weeks
export async function getDashboardStats(req, res) {
  const params = [res.locals.userId, res.locals.timezone, req.query.from, req.query.to];
  const inPeriod = "($3::date IS NULL OR created_on >= $3) AND ($4::date IS NULL OR created_on <= $4)";

  const [tasks, projects] = await Promise.all([
    // Overdue is every task that is not completed and has a due date before today, whatever its status says
    pool.query(
      `WITH dated AS (
         SELECT status, due_date, (created_at AT TIME ZONE $2)::date AS created_on,
           (updated_at AT TIME ZONE $2)::date AS updated_on, (now() AT TIME ZONE $2)::date AS today
         FROM df_tasks WHERE user_id = $1
       ), tasks AS (
         SELECT *, ${inPeriod} AS in_period, status = 'done' AS is_completed, status <> 'done' AS is_pending,
           (status <> 'done' AND due_date < today) IS TRUE AS is_overdue
         FROM dated
       )
       SELECT
         count(*) FILTER (WHERE in_period)::int AS total_tasks,
         count(*) FILTER (WHERE in_period AND is_pending)::int AS pending_tasks,
         count(*) FILTER (WHERE in_period AND is_overdue)::int AS overdue_tasks,
         count(*) FILTER (WHERE in_period AND is_completed)::int AS completed_tasks,
         ${vsLastWeek("is_pending", "created_on")} AS pending_tasks_vs_last_week,
         ${vsLastWeek("is_overdue", "due_date")} AS overdue_tasks_vs_last_week,
         ${vsLastWeek("is_completed", "updated_on")} AS completed_tasks_vs_last_week
       FROM tasks`,
      params,
    ),
    pool.query(
      `WITH projects AS (
         SELECT is_active, (created_at AT TIME ZONE $2)::date AS created_on, (now() AT TIME ZONE $2)::date AS today
         FROM df_projects WHERE user_id = $1
       )
       SELECT
         count(*) FILTER (WHERE ${inPeriod})::int AS total_projects,
         count(*) FILTER (WHERE ${inPeriod} AND is_active)::int AS active_projects,
         ${vsLastWeek("true", "created_on")} AS projects_vs_last_week
       FROM projects`,
      params,
    ),
  ]);
  res.json({ ...tasks.rows[0], ...projects.rows[0] });
}

// Get how many tasks were completed on each day of the last 12 months, for the Task completion chart.
// A task counts on the day it last changed, as no column says when it was completed
export async function getTaskCompletion(_req, res) {
  const { rows } = await pool.query(
    `SELECT (updated_at AT TIME ZONE $2)::date AS date, count(*)::int AS completed_tasks FROM df_tasks
     WHERE user_id = $1 AND status = 'done'
       AND updated_at AT TIME ZONE $2 >= date_trunc('month', now() AT TIME ZONE $2) - interval '11 months'
     GROUP BY 1 ORDER BY 1`,
    [res.locals.userId, res.locals.timezone],
  );
  res.json(rows);
}

// Get the numbers of the Weekly insights card. A week starts on Monday.
// busiest_day has the most tasks due, such as "Tuesday". Null when nothing is due
export async function getWeeklyInsights(_req, res) {
  const { rows } = await pool.query(
    `WITH tasks AS (
       SELECT due_date, status = 'done' AS is_completed, (updated_at AT TIME ZONE $2)::date AS updated_on,
         date_trunc('week', now() AT TIME ZONE $2)::date AS monday
       FROM df_tasks WHERE user_id = $1
     )
     SELECT
       count(*) FILTER (WHERE is_completed AND updated_on >= monday)::int AS completed_this_week,
       count(*) FILTER (WHERE is_completed AND monday - updated_on BETWEEN 1 AND 7)::int AS completed_last_week,
       count(*) FILTER (WHERE due_date - monday BETWEEN 0 AND 6)::int AS due_this_week,
       (SELECT to_char(due_date, 'FMDay') FROM tasks WHERE due_date - monday BETWEEN 0 AND 6
        GROUP BY due_date ORDER BY count(*) DESC, due_date LIMIT 1) AS busiest_day
     FROM tasks`,
    [res.locals.userId, res.locals.timezone],
  );
  res.json(rows[0]);
}

// Get the numbers of the Activity snapshot card: what is not completed on the user's own projects
export async function getActivitySnapshot(_req, res) {
  const { rows } = await pool.query(
    `SELECT
       (SELECT count(*)::int FROM df_activity_tasks
        WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS open_client_tasks,
       (SELECT count(*)::int FROM df_activity_meetings
        WHERE status <> 'completed' AND project_id IN (${OWN_PROJECTS})) AS open_meetings`,
    [res.locals.userId],
  );
  res.json(rows[0]);
}
