import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = "id, note_id, user_id, url, label, created_at";

// Get the links of one note (?note_id=), newest first
router.get("/", async (req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_note_links WHERE user_id = $1 AND note_id = $2 ORDER BY created_at DESC`,
    [res.locals.userId, req.query.note_id],
  );
  res.json(rows);
});

// Add a link to a note
router.post("/", async (req, res) => {
  const { note_id, url, label } = req.body ?? {};
  if (!isFilled(url)) return res.status(400).json({ error: "Link is required." });

  // Inserts nothing when the note is not the user's own
  const { rows } = await pool.query(
    `INSERT INTO df_note_links (user_id, note_id, url, label)
     SELECT $1, id, $3, $4 FROM df_notes WHERE id = $2 AND user_id = $1 RETURNING ${COLUMNS}`,
    [res.locals.userId, note_id, url.trim(), label],
  );
  if (!rows.length) return res.status(404).json({ error: "Note not found." });
  res.status(201).json(rows[0]);
});

// Update a link
router.put("/:id", async (req, res) => {
  const { url, label } = req.body ?? {};
  if (!isFilled(url)) return res.status(400).json({ error: "Link is required." });

  const { rows } = await pool.query(
    `UPDATE df_note_links SET url = $1, label = $2 WHERE id = $3 AND user_id = $4 RETURNING ${COLUMNS}`,
    [url.trim(), label, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Link not found." });
  res.json(rows[0]);
});

// Delete a link
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_note_links WHERE id = $1 AND user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Link not found." });
  res.json({ success: true });
});

export default router;
