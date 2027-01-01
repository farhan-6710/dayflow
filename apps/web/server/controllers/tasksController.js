import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";

// Every task comes with its project's name and the project's client. A personal task has neither
export const SELECT_TASKS = `
  SELECT t.id, t.user_id, t.project_id, t.title, t.description, t.status, t.priority, t.due_date, t.due_time,
    t.sort_order, t.created_at, t.updated_at, p.name AS project_name, p.project_for AS client_id
  FROM df_tasks t LEFT JOIN df_projects p ON p.id = t.project_id`;

// A task is personal (no project) or on one of the user's own projects
async function isOwnProject(projectId, userId) {
  if (!projectId) return true;
  const { rows } = await pool.query("SELECT 1 FROM df_projects WHERE id = $1 AND user_id = $2", [projectId, userId]);
  return rows.length > 0;
}

// Get one task of the user, with its project
async function findTask(id, userId) {
  const { rows } = await pool.query(`${SELECT_TASKS} WHERE t.id = $1 AND t.user_id = $2`, [id, userId]);
  return rows[0];
}

// Get the tasks due from ?from= to ?to=, of one project (?project_id=) or of one client (?client_id=).
// Without a filter it answers every task. Only older desktop apps still ask for that
export async function getTasks(req, res) {
  const { from, to, project_id, client_id } = req.query;
  const { rows } = await pool.query(
    `${SELECT_TASKS} WHERE t.user_id = $1
       AND ($2::date IS NULL OR t.due_date >= $2) AND ($3::date IS NULL OR t.due_date <= $3)
       AND ($4::uuid IS NULL OR t.project_id = $4) AND ($5::uuid IS NULL OR p.project_for = $5)
     ORDER BY t.due_date NULLS LAST, t.sort_order, t.created_at DESC`,
    [res.locals.userId, from, to, project_id, client_id],
  );
  res.json(rows);
}

// Create a task, at the top of its day. The other tasks keep their number, so their updated_at stays the same
export async function createTask(req, res) {
  const { title, description, status, priority, due_date, due_time, project_id } = req.body;
  const userId = res.locals.userId;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(await isOwnProject(project_id, userId))) return res.status(404).json({ error: "Project not found." });

  const { rows } = await pool.query(
    `INSERT INTO df_tasks (user_id, title, description, status, priority, due_date, due_time, project_id, completed_at,
       sort_order)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, CASE WHEN $4 = 'done' THEN now() END,
       COALESCE((SELECT min(sort_order) FROM df_tasks
                 WHERE user_id = $1 AND due_date IS NOT DISTINCT FROM $6::date), 1) - 1)
     RETURNING id`,
    [userId, title.trim(), description, status, priority, due_date, due_time, project_id || null],
  );
  res.status(201).json(await findTask(rows[0].id, userId));
}

// Save the order of the list: the first id gets 1, the next 2, and so on
export async function reorderTasks(req, res) {
  await pool.query(
    `UPDATE df_tasks t SET sort_order = o.position
     FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
     WHERE t.id = o.id AND t.user_id = $2`,
    [req.body.ids ?? [], res.locals.userId],
  );
  res.json({ success: true });
}

// Update a task. It keeps the time it was completed while it stays done, and loses it when it is opened again
export async function updateTask(req, res) {
  const { title, description, status, priority, due_date, due_time, project_id } = req.body;
  const userId = res.locals.userId;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(await isOwnProject(project_id, userId))) return res.status(404).json({ error: "Project not found." });

  await pool.query(
    `UPDATE df_tasks
     SET title = $1, description = $2, status = $3, priority = $4, due_date = $5, due_time = $6, project_id = $7,
       completed_at = CASE WHEN $3 = 'done' THEN COALESCE(completed_at, now()) END
     WHERE id = $8 AND user_id = $9`,
    [title.trim(), description, status, priority, due_date, due_time, project_id || null, req.params.id, userId],
  );
  const task = await findTask(req.params.id, userId);
  if (!task) return res.status(404).json({ error: "Task not found." });
  res.json(task);
}

// Delete a task
export async function deleteTask(req, res) {
  const { rows } = await pool.query("DELETE FROM df_tasks WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Task not found." });
  res.json({ success: true });
}
