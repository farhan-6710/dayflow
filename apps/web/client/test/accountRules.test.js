import { describe, expect, test } from "vitest";

import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";
import { isSameEmail } from "@/utils/auth/isSameEmail";
import { isPasswordRecoverySession } from "@/utils/auth/passwordRecovery";

// A session whose login token holds these claims, written the way login tokens are
function sessionWith(claims) {
  const bytes = new TextEncoder().encode(JSON.stringify(claims));
  const encoded = btoa(String.fromCharCode(...bytes)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
  return { access_token: `header.${encoded}.signature` };
}

// A time so many minutes ago, in seconds, as in a login token
const minutesAgo = (minutes) => Math.floor(Date.now() / 1000) - minutes * 60;

describe("isPasswordRecoverySession", () => {
  test("a reset link opens the form for an hour", () => {
    expect(isPasswordRecoverySession(sessionWith({ amr: [{ method: "recovery", timestamp: minutesAgo(0) }] }))).toBe(true);
    expect(isPasswordRecoverySession(sessionWith({ amr: [{ method: "recovery", timestamp: minutesAgo(59) }] }))).toBe(true);
    expect(isPasswordRecoverySession(sessionWith({ amr: [{ method: "recovery", timestamp: minutesAgo(61) }] }))).toBe(false);
  });

  test("names with accents and emoji in the token do no harm", () => {
    const claims = { user_metadata: { full_name: "Zoë Ünal 🌿???>>>" }, amr: [{ method: "recovery", timestamp: minutesAgo(1) }] };
    expect(isPasswordRecoverySession(sessionWith(claims))).toBe(true);
  });

  test.each(["password", "oauth"])("signing in with %s does not open the form", (method) => {
    expect(isPasswordRecoverySession(sessionWith({ amr: [{ method, timestamp: minutesAgo(1) }] }))).toBe(false);
  });

  test("no session, or a token that says nothing, does not open the form", () => {
    expect(isPasswordRecoverySession(null)).toBe(false);
    expect(isPasswordRecoverySession(sessionWith({}))).toBe(false);
    expect(isPasswordRecoverySession({ access_token: "not-a-token" })).toBe(false);
  });
});

test("an email is the same whatever its capitals and the spaces around it", () => {
  expect(isSameEmail(" Asha@Example.com ", "asha@example.com")).toBe(true);
  expect(isSameEmail("asha@example.co", "asha@example.com")).toBe(false);
  expect(isSameEmail("", "asha@example.com")).toBe(false);
});

test("only the demo account is switched off", () => {
  expect(isDemoAccount({ email: DEMO_ACCOUNT.email.toUpperCase() })).toBe(true);
  expect(isDemoAccount({ email: "asha@example.com" })).toBe(false);
  expect(isDemoAccount(null)).toBe(false);
});
