import { findReturnAddressProblem } from "../lib/clientOrigins";
import { pool } from "../lib/db";
import { isFilled } from "../lib/isFilled";
import { deleteNoteImages } from "../lib/noteImages";
import { cameFromResetLink, getPasswordHash, isPasswordCorrect } from "../lib/password";
import { callAuth, createCodeSecret, toUser } from "../lib/supabaseAuth";

// Email a link to choose a new password
export async function requestPasswordReset(req, res) {
  const { email, redirect_to } = req.body;
  if (!isFilled(email)) return res.status(400).json({ error: "Email is required." });
  const addressProblem = findReturnAddressProblem(redirect_to);
  if (addressProblem) return res.status(400).json({ error: addressProblem });

  const { code_verifier, challenge } = createCodeSecret();
  await callAuth(`/recover?${new URLSearchParams({ redirect_to })}`, { data: { email: email.trim(), ...challenge } });
  res.json({ code_verifier });
}

// Set a new password. Someone who has one must know it, unless they just opened a password reset link
export async function updatePassword(req, res) {
  const { password, old_password } = req.body;
  if (!password) return res.status(400).json({ error: "Password is required." });

  const hash = await getPasswordHash(res.locals.userId);
  if (hash && !cameFromResetLink(res.locals.login)) {
    if (!old_password) {
      return res.status(400).json({ error: "Your old password is required. Update the app if it does not ask for it." });
    }
    if (!(await isPasswordCorrect(old_password, hash))) {
      return res.status(400).json({ error: "The old password is not correct." });
    }
  }

  const data = { password, data: { password_set: true } };
  res.json(toUser(await callAuth("/user", { method: "PUT", token: res.locals.token, data })));
}

// Ask to change the email. It changes once the links in both inboxes are opened
export async function updateEmail(req, res) {
  const { email, redirect_to } = req.body;
  if (!isFilled(email)) return res.status(400).json({ error: "Email is required." });
  const addressProblem = findReturnAddressProblem(redirect_to);
  if (addressProblem) return res.status(400).json({ error: addressProblem });

  const { code_verifier, challenge } = createCodeSecret();
  await callAuth(`/user?${new URLSearchParams({ redirect_to })}`, {
    method: "PUT",
    token: res.locals.token,
    data: { email: email.trim().toLowerCase(), ...challenge },
  });
  res.json({ code_verifier });
}

// Delete the account: the note images, then the login. The database deletes the user's rows with the login
export async function deleteAccount(req, res) {
  const hash = await getPasswordHash(res.locals.userId);
  if (hash && !(await isPasswordCorrect(req.body.password, hash))) {
    return res.status(400).json({ error: "The password is not correct." });
  }

  await deleteNoteImages(res.locals.userId, res.locals.token);
  const { rows } = await pool.query("DELETE FROM auth.users WHERE id = $1 RETURNING id", [res.locals.userId]);
  if (!rows.length) return res.status(404).json({ error: "Account not found." });
  res.json({ success: true });
}
