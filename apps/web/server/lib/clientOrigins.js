import { isFilled } from "./isFilled";

// The addresses of our web and desktop app. Vite uses 5173, or 5174 when that is taken. The live site is in the
// default because the mobile app returns through a page there
const DEFAULT_ORIGINS = "http://localhost:5173,http://localhost:5174,https://dayflow-web-version.vercel.app";

export const CLIENT_ORIGINS = (process.env.CLIENT_ORIGIN || DEFAULT_ORIGINS).split(",").map((origin) => origin.trim());

// The link that opens the mobile app
const MOBILE_APP_LINK = "dayflow://auth/callback";

// Why an email link or Google may not return to this address, or null when it may.
// The "/" matters: "https://our-app.com.other.com" also starts with our address
export function findReturnAddressProblem(address) {
  const problem = "This return address is not allowed.";
  if (!isFilled(address)) return problem;

  const isOurPage = CLIENT_ORIGINS.some((origin) => address === origin || address.startsWith(`${origin}/`));
  return isOurPage || address === MOBILE_APP_LINK ? null : problem;
}
