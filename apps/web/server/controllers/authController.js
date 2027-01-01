import { findReturnAddressProblem } from "../lib/clientOrigins";
import { isFilled } from "../lib/isFilled";
import { callSupabase, SUPABASE_URL } from "../lib/supabase";
import { callAuth, createCodeSecret, toSession, toUser } from "../lib/supabaseAuth";

// Sign in with email and password
export async function login(req, res) {
  const { email, password } = req.body;
  if (!isFilled(email) || !password) return res.status(400).json({ error: "Email and password are required." });

  const answer = await callAuth("/token?grant_type=password", { data: { email: email.trim(), password } });
  res.json(toSession(answer));
}

// Create an account. `session` is null until the person opens the link in the confirmation email
export async function signup(req, res) {
  const { full_name, email, password, redirect_to } = req.body;
  if (!isFilled(full_name) || !isFilled(email) || !password) {
    return res.status(400).json({ error: "Name, email and password are required." });
  }
  const addressProblem = findReturnAddressProblem(redirect_to);
  if (addressProblem) return res.status(400).json({ error: addressProblem });

  const { code_verifier, challenge } = createCodeSecret();
  const answer = await callAuth(`/signup?${new URLSearchParams({ redirect_to })}`, {
    data: { email: email.trim(), password, data: { full_name: full_name.trim() }, ...challenge },
  });
  res.status(201).json({ session: answer.access_token ? toSession(answer) : null, code_verifier });
}

// Give the address of Google's sign-in page
export async function startGoogleLogin(req, res) {
  const { redirect_to } = req.body;
  const addressProblem = findReturnAddressProblem(redirect_to);
  if (addressProblem) return res.status(400).json({ error: addressProblem });

  const { code_verifier, challenge } = createCodeSecret();
  const params = new URLSearchParams({
    provider: "google",
    redirect_to,
    access_type: "offline",
    prompt: "consent",
    ...challenge,
  });
  res.json({ url: `${SUPABASE_URL}/auth/v1/authorize?${params}`, code_verifier });
}

// Trade the code from Google or an email link for a session
export async function exchangeCode(req, res) {
  const { code, code_verifier } = req.body;
  if (!isFilled(code) || !isFilled(code_verifier)) return res.status(400).json({ error: "This link is not valid." });

  res.json(toSession(await callAuth("/token?grant_type=pkce", { data: { auth_code: code, code_verifier } })));
}

// Get a new session before the old one runs out
export async function refreshSession(req, res) {
  const { refresh_token } = req.body;
  if (!isFilled(refresh_token)) return res.status(400).json({ error: "Sign in to continue." });

  res.json(toSession(await callAuth("/token?grant_type=refresh_token", { data: { refresh_token } })));
}

// Sign out on this device only. Signing out everywhere would end every visitor's demo session
export async function logout(_req, res) {
  try {
    await callSupabase("/auth/v1/logout?scope=local", { token: res.locals.token });
  } catch (error) {
    // Already signed out is fine
    if (error.status !== 401 && error.status !== 404) throw error;
  }
  res.json({ success: true });
}

// Get the signed-in user as Supabase knows them now, such as after an email change
export async function getUser(_req, res) {
  res.json(toUser(await callAuth("/user", { method: "GET", token: res.locals.token })));
}
