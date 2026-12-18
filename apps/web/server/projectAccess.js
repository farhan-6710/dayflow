import { pool } from "./db";

// Who may reach a project. Used inside "project_id IN (...)", with the signed-in user's id as $1

// Projects the user owns as a freelancer
export const OWN_PROJECTS = `SELECT id FROM df_projects WHERE user_id = $1`;

// Projects shared with the user as a client. The client must belong to the project's owner
export const SHARED_PROJECTS = `
  SELECT p.id FROM df_projects p
  JOIN df_clients c ON c.id = p.project_for AND c.owner_user_id = p.user_id
  WHERE c.auth_user_id = $1 AND c.portal_enabled AND c.is_active AND p.is_active`;

// Activities the user may change: all on their own projects, and the ones they raised as a client
export const CAN_CHANGE_ACTIVITY = `(
  project_id IN (${OWN_PROJECTS})
  OR (raised_by = 'client' AND project_id IN (${SHARED_PROJECTS}))
)`;

// A freelancer adds activities to their own projects, a client to the ones shared with them
export async function canAddActivity(userId, projectId, raisedBy) {
  const projects = raisedBy === "client" ? SHARED_PROJECTS : OWN_PROJECTS;
  const { rows } = await pool.query(`SELECT 1 WHERE $2::uuid IN (${projects})`, [userId, projectId]);
  return rows.length > 0;
}
