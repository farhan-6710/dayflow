import { verifyLogin } from "./verifyLogin";

// Lets only signed-in users through, and puts their id, token and what the token says in res.locals
export async function requireUser(req, res, next) {
  const token = req.headers.authorization?.replace("Bearer ", "");
  if (!token) {
    return res.status(401).json({ error: "Sign in to continue." });
  }

  const login = await verifyLogin(token);
  if (!login) {
    return res.status(401).json({ error: "Your session has ended. Sign in again." });
  }

  res.locals.userId = login.sub;
  res.locals.login = login;
  res.locals.token = token;
  next();
}
