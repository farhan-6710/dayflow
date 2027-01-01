// The login that every visitor can try
export const DEMO_EMAIL = "dayflow.demo@gmail.com";

// Keeps the demo account the same for everyone: its login, name and picture can't be changed
export function protectDemoAccount(_req, res, next) {
  if (res.locals.login.email === DEMO_EMAIL) {
    return res.status(403).json({ error: "The demo account can't be changed." });
  }
  next();
}
