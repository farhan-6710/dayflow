import { pool } from "../db";
import { isFilled } from "../isFilled";
import { canAddActivity, CAN_CHANGE_ACTIVITY, OWN_PROJECTS, SHARED_PROJECTS } from "../projectAccess";

// How two browsers find a way to each other. STUN is enough for most networks. A strict one, such as in some
// offices, also needs a TURN server, which passes the video on
const ICE_SERVERS = [{ urls: "stun:stun.l.google.com:19302" }];
if (process.env.TURN_URL) {
  ICE_SERVERS.push({
    urls: process.env.TURN_URL.split(","),
    username: process.env.TURN_USERNAME,
    credential: process.env.TURN_CREDENTIAL,
  });
}

// Get one meeting for its freelancer or client, with their own name and side. Undefined for anyone else
export async function findMeeting(id, userId) {
  const { rows } = await pool.query(
    `SELECT a.id, a.title, a.status, a.from_date, a.from_time, a.project_id, p.name AS project_name,
       CASE WHEN p.user_id = $1 THEN 'workspace' ELSE 'client' END AS my_side,
       COALESCE(NULLIF(trim(me.display_name), ''), 'Guest') AS my_name
     FROM df_activity_meetings a JOIN df_projects p ON p.id = a.project_id JOIN df_profiles me ON me.id = $1
     WHERE a.id = $2 AND (a.project_id IN (${OWN_PROJECTS}) OR a.project_id IN (${SHARED_PROJECTS}))`,
    [userId, id],
  );
  return rows[0];
}

// Get a meeting, with what the browser needs to start the video call
export async function getActivityMeeting(req, res) {
  const meeting = await findMeeting(req.params.id, res.locals.userId);
  if (!meeting) return res.status(404).json({ error: "Meeting not found." });
  res.json({ ...meeting, ice_servers: ICE_SERVERS });
}

// Create a meeting on a project
export async function createActivityMeeting(req, res) {
  const { project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }

  const { rows } = await pool.query(
    `INSERT INTO df_activity_meetings (project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) RETURNING *`,
    [project_id, raised_by, title.trim(), description, status, from_date, from_time, to_date, to_time, venue],
  );
  res.status(201).json(rows[0]);
}

// Update a meeting
export async function updateActivityMeeting(req, res) {
  const { title, description, status, from_date, from_time, to_date, to_time, venue } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });

  const { rows } = await pool.query(
    `UPDATE df_activity_meetings
     SET title = $3, description = $4, status = $5, from_date = $6, from_time = $7, to_date = $8, to_time = $9, venue = $10
     WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, title.trim(), description, status, from_date, from_time, to_date, to_time, venue],
  );
  if (!rows.length) return res.status(404).json({ error: "Meeting not found." });
  res.json(rows[0]);
}

// Change only the status of a meeting
export async function updateActivityMeetingStatus(req, res) {
  const { rows } = await pool.query(
    `UPDATE df_activity_meetings SET status = $3 WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, req.body.status],
  );
  if (!rows.length) return res.status(404).json({ error: "Meeting not found." });
  res.json(rows[0]);
}

// Delete a meeting
export async function deleteActivityMeeting(req, res) {
  const { rows } = await pool.query(
    `DELETE FROM df_activity_meetings WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING id`,
    [res.locals.userId, req.params.id],
  );
  if (!rows.length) return res.status(404).json({ error: "Meeting not found." });
  res.json({ success: true });
}
