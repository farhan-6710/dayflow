import { verifyLogin } from "./verifyLogin";

// Lets only signed-in users through, and puts their id and token in res.locals
export async function requireUser(req, res, next) {
  const token = req.headers.authorization?.replace("Bearer ", "");
  if (!token) {
    return res.status(401).json({ error: "Sign in to continue." });
  }

  const userId = await verifyLogin(token);
  if (!userId) {
    return res.status(401).json({ error: "Your session has ended. Sign in again." });
  }

  res.locals.userId = userId;
  res.locals.token = token;
  next();
}
