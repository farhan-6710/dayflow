import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";
import { decryptText, encryptText } from "../lib/secretText";

// The user's own Gemini API key. It is stored encrypted, and never logged or sent back

const GEMINI_KEY_PATTERN = /^[\w.-]{20,200}$/;
const NOT_A_KEY = "This is not a Gemini API key. Paste the whole key from Google AI Studio.";

// Read the saved key. A saved one without a `key` can't be decrypted
export async function readAssistantKey(userId) {
  const { rows } = await pool.query("SELECT assistant_key FROM df_assistant_keys WHERE user_id = $1", [userId]);
  const encrypted = rows[0]?.assistant_key;
  if (!encrypted) return { isSaved: false, key: null };
  return { isSaved: true, key: decryptText(encrypted, userId) };
}

// Get whether a key is saved, and its last 4 characters. They are null for a key that can't be decrypted
export async function getAssistantKey(_req, res) {
  const { isSaved, key } = await readAssistantKey(res.locals.userId);
  res.json({ is_saved: isSaved, last_four: key?.slice(-4) ?? null });
}

// Save the key, or replace it
export async function updateAssistantKey(req, res) {
  const { assistant_key } = req.body;
  if (!isFilled(assistant_key) || !GEMINI_KEY_PATTERN.test(assistant_key.trim())) {
    return res.status(400).json({ error: NOT_A_KEY });
  }

  const { userId } = res.locals;
  const encrypted = encryptText(assistant_key.trim(), userId);
  await pool.query(
    `INSERT INTO df_assistant_keys (user_id, assistant_key) VALUES ($1, $2)
     ON CONFLICT (user_id) DO UPDATE SET assistant_key = excluded.assistant_key`,
    [userId, encrypted],
  );
  res.json({ success: true });
}

// Remove the key
export async function deleteAssistantKey(_req, res) {
  await pool.query("DELETE FROM df_assistant_keys WHERE user_id = $1", [res.locals.userId]);
  res.json({ success: true });
}
