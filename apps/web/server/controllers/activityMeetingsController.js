import { pool } from "../lib/db";
import { createMeetLink } from "../lib/googleMeet";
import { isFilled } from "../lib/isFilled";
import { canAddActivity, CAN_CHANGE_ACTIVITY } from "../lib/projectAccess";
import { countMeetLink } from "../lib/rateLimits";

// Online meetings get a Google Meet link. Answers the link, or the status and error to send when there is none
async function meetLinkFor(req, res) {
  if (req.body.venue !== "online") return { link: null };
  try {
    await countMeetLink(req, res);
  } catch (error) {
    return { status: 429, error: error.message };
  }
  try {
    return { link: await createMeetLink(req.body) };
  } catch (error) {
    return { status: 502, error: error.message };
  }
}

// Create a meeting on a project. An online one is saved only with its Meet link
export async function createActivityMeeting(req, res) {
  const { project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  if (!(await canAddActivity(res.locals.userId, project_id, raised_by))) {
    return res.status(404).json({ error: "Project not found." });
  }
  const meet = await meetLinkFor(req, res);
  if (meet.error) return res.status(meet.status).json({ error: meet.error });

  const { rows } = await pool.query(
    `INSERT INTO df_activity_meetings
       (project_id, raised_by, title, description, status, from_date, from_time, to_date, to_time, venue, meet_link)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11) RETURNING *`,
    [project_id, raised_by, title.trim(), description, status, from_date, from_time, to_date, to_time, venue, meet.link],
  );
  res.status(201).json(rows[0]);
}

// Update a meeting. A meeting that becomes online gets a Meet link; one that has a link keeps it
export async function updateActivityMeeting(req, res) {
  const { title, description, status, from_date, from_time, to_date, to_time, venue } = req.body;
  if (!isFilled(title)) return res.status(400).json({ error: "Title is required." });
  const { rows: saved } = await pool.query(
    `SELECT meet_link FROM df_activity_meetings WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY}`,
    [res.locals.userId, req.params.id],
  );
  if (!saved.length) return res.status(404).json({ error: "Meeting not found." });
  const meet = saved[0].meet_link ? { link: saved[0].meet_link } : await meetLinkFor(req, res);
  if (meet.error) return res.status(meet.status).json({ error: meet.error });

  const { rows } = await pool.query(
    `UPDATE df_activity_meetings SET title = $3, description = $4, status = $5, from_date = $6, from_time = $7,
       to_date = $8, to_time = $9, venue = $10, meet_link = $11
     WHERE id = $2 AND ${CAN_CHANGE_ACTIVITY} RETURNING *`,
    [res.locals.userId, req.params.id, title.trim(), description, status, from_date, from_time, to_date, to_time, venue, meet.link],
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
