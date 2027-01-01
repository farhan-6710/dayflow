import { createRemoteJWKSet, errors, jwtVerify } from "jose";

import { SUPABASE_URL } from "./supabase";

// Supabase signs every login token. These are its public keys to check them with
const keys = createRemoteJWKSet(new URL(`${SUPABASE_URL}/auth/v1/.well-known/jwks.json`));

// What a login token says about the user (`sub` is their id), or null when the token is bad or old.
// Anything else, such as Supabase being down, throws
export async function verifyLogin(token) {
  if (!token) return null;

  try {
    const login = await jwtVerify(token, keys, {
      issuer: `${SUPABASE_URL}/auth/v1`,
      audience: "authenticated",
      requiredClaims: ["sub"],
    });
    return login.payload;
  } catch (error) {
    if (error instanceof errors.JOSEError && !(error instanceof errors.JWKSTimeout)) return null;
    throw error;
  }
}
