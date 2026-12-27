import { pool } from "../lib/db";

// Get the numbers on the Analytics page: the tasks by the status the user chose, and the notes of each project
export async function getAnalyticsStats(_req, res) {
  const params = [res.locals.userId];

  const [tasks, notes] = await Promise.all([
    pool.query(
      `SELECT count(*)::int AS total_tasks,
         count(*) FILTER (WHERE status = 'done')::int AS completed_tasks,
         json_build_object(
           'todo', count(*) FILTER (WHERE status = 'todo'),
           'in_progress', count(*) FILTER (WHERE status = 'in_progress'),
           'done', count(*) FILTER (WHERE status = 'done'),
           'overdue', count(*) FILTER (WHERE status = 'overdue')
         ) AS tasks_by_status
       FROM df_tasks WHERE user_id = $1`,
      params,
    ),
    // Most notes first. The notes without a project come last, with an empty project_name
    pool.query(
      `SELECT p.name AS project_name, count(*)::int AS total_notes
       FROM df_notes n LEFT JOIN df_projects p ON p.id = n.project_id
       WHERE n.user_id = $1 GROUP BY p.id ORDER BY p.id IS NULL, total_notes DESC, p.sort_order`,
      params,
    ),
  ]);
  const total_notes = notes.rows.reduce((sum, project) => sum + project.total_notes, 0);
  res.json({ ...tasks.rows[0], total_notes, notes_per_project: notes.rows });
}
