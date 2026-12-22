import { pool } from "./db";

// True when there is no client (null) or the client belongs to the user
export async function isOwnClient(clientId, userId) {
  if (!clientId) return true;
  const { rows } = await pool.query("SELECT 1 FROM df_clients WHERE id = $1 AND owner_user_id = $2", [clientId, userId]);
  return rows.length > 0;
}
