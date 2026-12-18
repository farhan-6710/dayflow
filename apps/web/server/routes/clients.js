import { Router } from "express";

import { pool } from "../db";
import { isFilled } from "../isFilled";

const router = Router();

const COLUMNS = `id, owner_user_id, company_name, client_name, mobile_number, email, secondary_contact_name,
  secondary_contact_number, website_url, is_active, portal_enabled, auth_user_id, created_at, updated_at`;

// Emails are stored in lower case, and an empty one as null
const cleanEmail = (email) => (isFilled(email) ? email.trim().toLowerCase() : null);

// Get all clients
router.get("/", async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_clients WHERE owner_user_id = $1 ORDER BY company_name`,
    [res.locals.userId],
  );
  res.json(rows);
});

// Get one client, or null when the user has no such client
router.get("/:id", async (req, res) => {
  const { rows } = await pool.query(`SELECT ${COLUMNS} FROM df_clients WHERE id = $1 AND owner_user_id = $2`, [
    req.params.id,
    res.locals.userId,
  ]);
  res.json(rows[0] ?? null);
});

// Create a client. Portal access starts off
router.post("/", async (req, res) => {
  const { company_name, client_name, mobile_number, email, secondary_contact_name, secondary_contact_number, website_url } =
    req.body ?? {};
  if (!isFilled(company_name)) return res.status(400).json({ error: "Company name is required." });

  const { rows } = await pool.query(
    `INSERT INTO df_clients (owner_user_id, company_name, client_name, mobile_number, email,
       secondary_contact_name, secondary_contact_number, website_url)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING ${COLUMNS}`,
    [res.locals.userId, company_name.trim(), client_name, mobile_number, cleanEmail(email),
      secondary_contact_name, secondary_contact_number, website_url],
  );
  res.status(201).json(rows[0]);
});

// Update a client. When the email changes, a database trigger disconnects the login and turns portal access off
router.put("/:id", async (req, res) => {
  const { company_name, client_name, mobile_number, email, secondary_contact_name, secondary_contact_number, website_url, is_active } =
    req.body ?? {};
  if (!isFilled(company_name)) return res.status(400).json({ error: "Company name is required." });

  const { rows } = await pool.query(
    `UPDATE df_clients
     SET company_name = $1, client_name = $2, mobile_number = $3, email = $4, secondary_contact_name = $5,
       secondary_contact_number = $6, website_url = $7, is_active = $8
     WHERE id = $9 AND owner_user_id = $10 RETURNING ${COLUMNS}`,
    [company_name.trim(), client_name, mobile_number, cleanEmail(email), secondary_contact_name,
      secondary_contact_number, website_url, is_active, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json(rows[0]);
});

// Give portal access. Only while the client still has the email the freelancer confirmed
router.put("/:id/portal-access", async (req, res) => {
  const { rows } = await pool.query(
    `UPDATE df_clients SET portal_enabled = true
     WHERE id = $1 AND owner_user_id = $2 AND email = $3 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId, req.body?.email],
  );
  if (!rows.length) return res.status(404).json({ error: "No client with this email." });
  res.json(rows[0]);
});

// Remove portal access
router.delete("/:id/portal-access", async (req, res) => {
  const { rows } = await pool.query(
    `UPDATE df_clients SET portal_enabled = false WHERE id = $1 AND owner_user_id = $2 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json(rows[0]);
});

// Delete a client
router.delete("/:id", async (req, res) => {
  const { rows } = await pool.query("DELETE FROM df_clients WHERE id = $1 AND owner_user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json({ success: true });
});

export default router;
