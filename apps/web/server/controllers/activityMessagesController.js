import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";
import { canAddActivity, findProjectPeople, OWN_PROJECTS, SHARED_PROJECTS } from "../lib/projectAccess";
import { io } from "../lib/socket";

const COLUMNS = "id, project_id, raised_by, body, workspace_reaction, client_reaction, edited_at, created_at";
const MAX_LENGTH = 4000;
const REACTIONS = ["👍", "❤️", "😂", "🎉", "👀", "🙏"];

// The messages the user wrote: as the project's freelancer, or as its client
const OWN_MESSAGE = `(
  (raised_by = 'workspace' AND project_id IN (${OWN_PROJECTS}))
  OR (raised_by = 'client' AND project_id IN (${SHARED_PROJECTS}))
)`;

// Why a text can't be a message, or null when it can
function problemWith(body) {
  if (!isFilled(body)) return "Write a message first.";
  if (body.trim().length > MAX_LENGTH) return `Keep a message under ${MAX_LENGTH} characters.`;
  return null;
}

// Show a new or changed message at once to both people of the project
async function showLive(message) {
  io.to(await findProjectPeople(message.project_id)).emit("activity-message", message);
}

// Get the chat of one project (?project_id=), oldest first, for its freelancer or client
export async function getActivityMessages(req, res) {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_activity_messages
     WHERE project_id = $2 AND (project_id IN (${OWN_PROJECTS}) OR project_id IN (${SHARED_PROJECTS}))
     ORDER BY created_at`,
    [res.locals.userId, req.query.project_id],
  );
  res.json(rows);
}

// Write a message
export async function createActivityMessage(req, res) {
  const { project_id, raised_by, body } = req.body;
  const problem = problemWith(body);
  if (problem) return res.status(400).json({ error: problem });
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_activity_messages (project_id, raised_by, body) VALUES ($1, $2, $3) RETURNING ${COLUMNS}`,
    [project_id, raised_by, body.trim()],
  );
  await showLive(rows[0]);
  res.status(201).json(rows[0]);
}

// Change the text of an own message
export async function updateActivityMessage(req, res) {
  const problem = problemWith(req.body.body);
  if (problem) return res.status(400).json({ error: problem });

  const { rows } = await pool.query(
    `UPDATE df_activity_messages SET body = $3, edited_at = now() WHERE id = $2 AND ${OWN_MESSAGE} RETURNING ${COLUMNS}`,
    [res.locals.userId, req.params.id, req.body.body.trim()],
  );
  if (!rows.length) return res.status(404).json({ error: "Message not found." });
  await showLive(rows[0]);
  res.json(rows[0]);
}

// React to any message of the chat, or take the reaction back with null. One reaction for each side
export async function reactToActivityMessage(req, res) {
  const { raised_by, reaction } = req.body;
  if (reaction !== null && !REACTIONS.includes(reaction)) {
    return res.status(400).json({ error: "This reaction is not available." });
  }

  const isClient = raised_by === "client";
  const { rows } = await pool.query(
    `UPDATE df_activity_messages SET ${isClient ? "client_reaction" : "workspace_reaction"} = $3
     WHERE id = $2 AND project_id IN (${isClient ? SHARED_PROJECTS : OWN_PROJECTS}) RETURNING ${COLUMNS}`,
    [res.locals.userId, req.params.id, reaction],
  );
  if (!rows.length) return res.status(404).json({ error: "Message not found." });
  await showLive(rows[0]);
  res.json(rows[0]);
}

// Delete an own message
export async function deleteActivityMessage(req, res) {
  const { rows } = await pool.query(
    `DELETE FROM df_activity_messages WHERE id = $2 AND ${OWN_MESSAGE} RETURNING id, project_id`,
    [res.locals.userId, req.params.id],
  );
  if (!rows.length) return res.status(404).json({ error: "Message not found." });
  io.to(await findProjectPeople(rows[0].project_id)).emit("activity-message-deleted", rows[0]);
  res.json({ success: true });
}
