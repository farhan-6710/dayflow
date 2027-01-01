import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";

const COLUMNS = `id, owner_user_id, company_name, client_name, mobile_number, email, secondary_contact_name,
  secondary_contact_number, website_url, color_hex, is_active, portal_enabled, auth_user_id, created_at, updated_at`;

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
// Emails are stored in lower case, and an empty one as null
const cleanEmail = (email) => (isFilled(email) ? email.trim().toLowerCase() : null);

// Why this client can't be saved, or null when it can. The form shows this text in a toast
async function findProblem({ company_name, email }, userId) {
  if (!isFilled(company_name)) return "Company name is required.";
  if (!cleanEmail(email)) return null;
  if (!EMAIL_PATTERN.test(cleanEmail(email))) return "Enter a valid email address.";
  if (await isOwnEmail(email, userId)) return "This is your own email. You can't add yourself as a client.";
  return null;
}

// Check if an email is the one the freelancer signs in with
async function isOwnEmail(email, userId) {
  const { rows } = await pool.query("SELECT 1 FROM auth.users WHERE id = $1 AND lower(email) = $2", [
    userId,
    cleanEmail(email),
  ]);
  return rows.length > 0;
}

// Get all clients
export async function getClients(_req, res) {
  const { rows } = await pool.query(
    `SELECT ${COLUMNS} FROM df_clients WHERE owner_user_id = $1 ORDER BY company_name`,
    [res.locals.userId],
  );
  res.json(rows);
}

// Get one client, or null when the user has no such client
export async function getClient(req, res) {
  const { rows } = await pool.query(`SELECT ${COLUMNS} FROM df_clients WHERE id = $1 AND owner_user_id = $2`, [
    req.params.id,
    res.locals.userId,
  ]);
  res.json(rows[0] ?? null);
}

// Create a client and its first project, named after the company (a client always has one). Portal access starts off
export async function createClient(req, res) {
  const { company_name, client_name, mobile_number, email, secondary_contact_name, secondary_contact_number, website_url, color_hex } =
    req.body;
  const problem = await findProblem(req.body, res.locals.userId);
  if (problem) return res.status(400).json({ error: problem });

  const { rows } = await pool.query(
    `WITH client AS (INSERT INTO df_clients (owner_user_id, company_name, client_name, mobile_number, email,
         secondary_contact_name, secondary_contact_number, website_url, color_hex)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING ${COLUMNS}),
     project AS (INSERT INTO df_projects (user_id, name, color_hex, project_for, sort_order)
       SELECT owner_user_id, company_name, color_hex, id,
         COALESCE((SELECT min(sort_order) FROM df_projects WHERE user_id = $1), 1) - 1 FROM client)
     SELECT ${COLUMNS} FROM client`,
    [res.locals.userId, company_name.trim(), client_name, mobile_number, cleanEmail(email),
      secondary_contact_name, secondary_contact_number, website_url, color_hex],
  );
  res.status(201).json(rows[0]);
}

// Update a client. When the email changes, a database trigger disconnects the login and turns portal access off
export async function updateClient(req, res) {
  const { company_name, client_name, mobile_number, email, secondary_contact_name, secondary_contact_number, website_url, color_hex, is_active } =
    req.body;
  const problem = await findProblem(req.body, res.locals.userId);
  if (problem) return res.status(400).json({ error: problem });

  const { rows } = await pool.query(
    `UPDATE df_clients
     SET company_name = $1, client_name = $2, mobile_number = $3, email = $4, secondary_contact_name = $5,
       secondary_contact_number = $6, website_url = $7, color_hex = $8, is_active = $9
     WHERE id = $10 AND owner_user_id = $11 RETURNING ${COLUMNS}`,
    [company_name.trim(), client_name, mobile_number, cleanEmail(email), secondary_contact_name,
      secondary_contact_number, website_url, color_hex, is_active, req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json(rows[0]);
}

// Give portal access. Only while the client still has the email the freelancer confirmed
export async function givePortalAccess(req, res) {
  if (await isOwnEmail(req.body.email, res.locals.userId)) {
    return res.status(400).json({ error: "This is your own email. You can't give yourself portal access." });
  }

  const { rows } = await pool.query(
    `UPDATE df_clients SET portal_enabled = true
     WHERE id = $1 AND owner_user_id = $2 AND email = $3 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId, req.body.email],
  );
  if (!rows.length) return res.status(404).json({ error: "The client's email has changed. Check it and try again." });
  res.json(rows[0]);
}

// Remove portal access
export async function removePortalAccess(req, res) {
  const { rows } = await pool.query(
    `UPDATE df_clients SET portal_enabled = false WHERE id = $1 AND owner_user_id = $2 RETURNING ${COLUMNS}`,
    [req.params.id, res.locals.userId],
  );
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json(rows[0]);
}

// Delete a client
export async function deleteClient(req, res) {
  const { rows } = await pool.query("DELETE FROM df_clients WHERE id = $1 AND owner_user_id = $2 RETURNING id", [
    req.params.id,
    res.locals.userId,
  ]);
  if (!rows.length) return res.status(404).json({ error: "Client not found." });
  res.json({ success: true });
}
