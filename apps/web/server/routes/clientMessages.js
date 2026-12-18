import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, client_id, body, created_at, updated_at";
const OWN_CLIENTS = "SELECT id FROM df_clients WHERE owner_user_id = $1";

// Get the messages of one client (?client_id=), oldest first
router.get("/", async (req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_client_messages
     WHERE client_id = $2 AND client_id IN (${OWN_CLIENTS}) ORDER BY created_at`,
    [res.locals.userId, req.query.client_id],
  );
  res.json(rows);
});

// Write a message
router.post("/", async (req, res) => {
  const { client_id, body } = req.body ?? {};
  if (!isFilled(body)) return res.status(400).json({ error: "Write a message first." });

  // Inserts nothing when the client is not the user's own
  const { rows } = await pool.query(
    `INSERT INTO df_client_messages (client_id, body)
     SELECT id, $3 FROM df_clients WHERE owner_user_id = $1 AND id = $2 RETURNING ${COLUMNS}`,
    [res.locals.userId, client_id, body.trim()],
  );
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.status(201).json(rows[0]);
});

// Update a message
router.put("/:id", async (req, res) => {
  if (!isFilled(req.body?.body)) return res.status(400).json({ error: "Write a message first." });

  const { rows } = await pool.query(
    `UPDATE df_client_messages SET body = $3 WHERE id = $2 AND client_id IN (${OWN_CLIENTS}) RETURNING ${COLUMNS}`,
    [res.locals.userId, req.params.id, req.body.body.trim()],
  );
  if (!rows.length) return res.status(404).json({ error: "Message not found." });
  res.json(rows[0]);
});

// Delete a message
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query(
    `DELETE FROM df_client_messages WHERE id = $2 AND client_id IN (${OWN_CLIENTS}) RETURNING id`,
    [res.locals.userId, req.params.id],
  );
  if (!rows.length) return res.status(404).json({ error: "Message not found." });
  res.json({ success: true });
});

export default router;
