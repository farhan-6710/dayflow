import { pool } from "../lib/db";
import { SELECT_TASKS } from "./tasksController";

// What Flowy searches. Both give the first 10 matches, and how many there are in all
const SEARCH_ROWS = 10;

// The words of a search text, in lower case
const toWords = (query) => String(query ?? "").toLowerCase().split(/\s+/).filter(Boolean);

// SQL: true when every word of the list in $2 is in the text. No words match everything
const hasEveryWord = (text) =>
  `NOT EXISTS (SELECT 1 FROM unnest($2::text[]) AS word WHERE strpos(lower(${text}), word) = 0)`;

// Find tasks by words in the title (?query=), ?status= and due date (?from= and ?to=).
// "open" is everything not done, "overdue" is open with a due date before today. The others are the saved status
export async function searchTasks(req, res) {
  const { query, status, from, to } = req.query;

  const where = `t.user_id = $1 AND ${hasEveryWord("t.title")}
    AND CASE $3::text
      WHEN 'open' THEN t.status <> 'done'
      WHEN 'overdue' THEN t.status <> 'done' AND t.due_date < (now() AT TIME ZONE $4)::date
      ELSE $3 IS NULL OR t.status = $3 END
    AND ($5::date IS NULL OR t.due_date >= $5) AND ($6::date IS NULL OR t.due_date <= $6)`;
  const params = [res.locals.userId, toWords(query), status, res.locals.timezone, from, to];

  const [tasks, count] = await Promise.all([
    pool.query(`${SELECT_TASKS} WHERE ${where} ORDER BY t.due_date NULLS LAST, t.sort_order LIMIT ${SEARCH_ROWS}`, params),
    pool.query(`SELECT count(*)::int AS total_tasks FROM df_tasks t WHERE ${where}`, params),
  ]);
  res.json({ tasks: tasks.rows, total_tasks: count.rows[0].total_tasks });
}

// Find notes by words in the title and text (?query=), the newest first
export async function searchNotes(req, res) {
  const where = `n.user_id = $1 AND ${hasEveryWord("n.title || ' ' || COALESCE(n.body, '')")}`;
  const params = [res.locals.userId, toWords(req.query.query)];

  const [notes, count] = await Promise.all([
    pool.query(
      `SELECT n.id, n.title, left(n.body, 160) AS snippet, n.project_id, p.name AS project_name
       FROM df_notes n LEFT JOIN df_projects p ON p.id = n.project_id
       WHERE ${where} ORDER BY n.updated_at DESC LIMIT ${SEARCH_ROWS}`,
      params,
    ),
    pool.query(`SELECT count(*)::int AS total_notes FROM df_notes n WHERE ${where}`, params),
  ]);
  res.json({ notes: notes.rows, total_notes: count.rows[0].total_notes });
}
