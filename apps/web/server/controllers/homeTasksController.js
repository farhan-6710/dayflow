import { pool } from "../lib/db";
import { SELECT_TASKS } from "./tasksController";

const HOME_ROWS = 4;
const TODAY = "(now() AT TIME ZONE $2)::date";

// Get what Home in the mobile app shows: today's tasks, and the nearest overdue and upcoming ones.
// total_… counts them all. WITH TIES also gives the other tasks of the last day, so the app can sort that day by time
export async function getHomeTasks(_req, res) {
  const params = [res.locals.userId, res.locals.timezone];

  const [totals, today, overdue, upcoming] = await Promise.all([
    pool.query(
      `SELECT count(*)::int AS total_tasks,
         count(*) FILTER (WHERE status <> 'done' AND due_date < ${TODAY})::int AS total_overdue_tasks,
         count(*) FILTER (WHERE status <> 'done' AND due_date > ${TODAY})::int AS total_upcoming_tasks
       FROM df_tasks WHERE user_id = $1`,
      params,
    ),
    pool.query(`${SELECT_TASKS} WHERE t.user_id = $1 AND t.due_date = ${TODAY} ORDER BY t.sort_order`, params),
    pool.query(
      `${SELECT_TASKS} WHERE t.user_id = $1 AND t.status <> 'done' AND t.due_date < ${TODAY}
       ORDER BY t.due_date DESC FETCH FIRST ${HOME_ROWS} ROWS WITH TIES`,
      params,
    ),
    pool.query(
      `${SELECT_TASKS} WHERE t.user_id = $1 AND t.status <> 'done' AND t.due_date > ${TODAY}
       ORDER BY t.due_date FETCH FIRST ${HOME_ROWS} ROWS WITH TIES`,
      params,
    ),
  ]);
  res.json({
    ...totals.rows[0],
    today_tasks: today.rows,
    overdue_tasks: overdue.rows,
    upcoming_tasks: upcoming.rows,
  });
}
