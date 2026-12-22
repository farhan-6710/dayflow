import { pool } from "./db";

// True when there is no client (null) or the client belongs to the user
export async function isOwnClient(clientId, userId) {
  if (!clientId) return true;
  const { rows } = await pool.query("SELECT 1 FROM df_clients WHERE id = $1 AND owner_user_id = $2", [clientId, userId]);
  return rows.length > 0;
}

// Every client keeps at least one project. True when the project is its client's last one, and it would
// leave that client: when it is deleted (newClientId null) or moved to someone else
export async function isLastProjectOfClient(projectId, userId, newClientId = null) {
  const { rows } = await pool.query(
    `SELECT 1 FROM df_projects p
     WHERE p.id = $1 AND p.user_id = $2 AND p.project_for IS NOT NULL AND p.project_for IS DISTINCT FROM $3::uuid
       AND NOT EXISTS (SELECT 1 FROM df_projects o WHERE o.project_for = p.project_for AND o.id <> p.id)`,
    [projectId, userId, newClientId || null],
  );
  return rows.length > 0;
}
