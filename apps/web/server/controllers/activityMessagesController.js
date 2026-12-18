import { pool } from "../db";
import { isFilled } from "../isFilled";
import { canAddActivity, findProjectPeople, OWN_PROJECTS, SHARED_PROJECTS } from "../projectAccess";
import { io } from "../socket";

const MAX_LENGTH = 4000;

// Get the chat of one project (?project_id=), oldest first, for its freelancer or client
export async function getActivityMessages(req, res) {
  const { rows } = await pool.query(
    `SELECT * FROM df_activity_messages
     WHERE project_id = $2 AND (project_id IN (${OWN_PROJECTS}) OR project_id IN (${SHARED_PROJECTS}))
     ORDER BY created_at`,
    [res.locals.userId, req.query.project_id],
  );
  res.json(rows);
}

// Write a message, then show it at once to both people of the project
export async function createActivityMessage(req, res) {
  const { project_id, raised_by, body } = req.body;
  if (!isFilled(body)) return res.status(400).json({ error: "Write a message first." });
  if (body.trim().length > MAX_LENGTH) {
    return res.status(400).json({ error: `Keep a message under ${MAX_LENGTH} characters.` });
  }
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }

  const { rows } = await pool.query(
    "INSERT INTO df_activity_messages (project_id, raised_by, body) VALUES ($1, $2, $3) RETURNING *",
    [project_id, raised_by, body.trim()],
  );
  io.to(await findProjectPeople(project_id)).emit("activity-message", rows[0]);
  res.status(201).json(rows[0]);
}
