import { isFilled } from "../lib/isFilled";
import { callAuth, createCodeSecret, toUser } from "../lib/supabaseAuth";

// Email a link to choose a new password
export async function requestPasswordReset(req, res) {
  const { email, redirect_to = "" } = req.body;
  if (!isFilled(email)) return res.status(400).json({ error: "Email is required." });

  const { code_verifier, challenge } = createCodeSecret();
  await callAuth(`/recover?${new URLSearchParams({ redirect_to })}`, { data: { email: email.trim(), ...challenge } });
  res.json({ code_verifier });
}

// Set a new password
export async function updatePassword(req, res) {
  const { password } = req.body;
  if (!password) return res.status(400).json({ error: "Password is required." });

  const data = { password, data: { password_set: true } };
  res.json(toUser(await callAuth("/user", { method: "PUT", token: res.locals.token, data })));
}

// Ask to change the email. It changes once the links in both inboxes are opened
export async function updateEmail(req, res) {
  const { email, redirect_to = "" } = req.body;
  if (!isFilled(email)) return res.status(400).json({ error: "Email is required." });

  const { code_verifier, challenge } = createCodeSecret();
  await callAuth(`/user?${new URLSearchParams({ redirect_to })}`, {
    method: "PUT",
    token: res.locals.token,
    data: { email: email.trim().toLowerCase(), ...challenge },
  });
  res.json({ code_verifier });
}
