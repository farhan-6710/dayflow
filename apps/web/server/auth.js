import { createRemoteJWKSet, errors, jwtVerify } from "jose";

const SUPABASE_URL = process.env.SUPABASE_URL;
if (!SUPABASE_URL) {
  throw new Error("SUPABASE_URL is missing. Add it to apps/web/server/.env.");
}

// Supabase signs every login token. These are its public keys to check them with
const keys = createRemoteJWKSet(new URL(`${SUPABASE_URL}/auth/v1/.well-known/jwks.json`));

// Lets only signed-in users through, and puts their id in res.locals.userId
export async function requireUser(req, res, next) {
  const token = req.headers.authorization?.replace("Bearer ", "");
  if (!token) {
    return res.status(401).json({ error: "Sign in to continue." });
  }

  try {
    const { payload } = await jwtVerify(token, keys, {
      issuer: `${SUPABASE_URL}/auth/v1`,
      audience: "authenticated",
      requiredClaims: ["sub"],
    });
    res.locals.userId = payload.sub;
  } catch (error) {
    // A bad or old token. Anything else, such as Supabase being down, is a server error
    if (error instanceof errors.JOSEError && !(error instanceof errors.JWKSTimeout)) {
      return res.status(401).json({ error: "Your session has ended. Sign in again." });
    }
    throw error;
  }
  next();
}
