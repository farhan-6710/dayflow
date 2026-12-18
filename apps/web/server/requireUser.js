import { createRemoteJWKSet, errors, jwtVerify } from "jose";

import { SUPABASE_URL } from "./supabase";

// Supabase signs every login token. These are its public keys to check them with
const keys = createRemoteJWKSet(new URL(`${SUPABASE_URL}/auth/v1/.well-known/jwks.json`));

// Lets only signed-in users through, and puts their id and token in res.locals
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
    res.locals.token = token;
  } catch (error) {
    // A bad or old token. Anything else, such as Supabase being down, is a server error
    if (error instanceof errors.JOSEError && !(error instanceof errors.JWKSTimeout)) {
      return res.status(401).json({ error: "Your session has ended. Sign in again." });
    }
    throw error;
  }
  next();
}
