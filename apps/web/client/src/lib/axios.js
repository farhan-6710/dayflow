import axios from "axios";

import { API_URL } from "@/constants/API";
import { clearSession, getSession, saveSession } from "@/lib/session";
import { refreshSession } from "@/services/auth/authService";

const REFRESH_EARLY_MS = 60_000;

// The refresh that is running now, so requests at the same moment share it
let refreshing = null;

async function renewSession(refreshToken) {
  try {
    saveSession(await refreshSession({ refresh_token: refreshToken }));
  } catch (error) {
    // Refused: this login is over. Anything else, such as no connection, keeps it
    const status = error.cause?.response?.status;
    if (status !== 400 && status !== 401) throw error;
    clearSession();
  } finally {
    refreshing = null;
  }
}

// The login token, renewed first when it is about to run out. Undefined when nobody is signed in
export async function freshToken() {
  const session = getSession();
  if (session && session.expires_at - REFRESH_EARLY_MS < Date.now()) {
    refreshing ??= renewSession(session.refresh_token);
    await refreshing;
  }
  return getSession()?.access_token;
}

// Every request carries the login token, and the time zone, so the server knows when the user's day starts
axios.interceptors.request.use(async (config) => {
  config.headers.Timezone = Intl.DateTimeFormat().resolvedOptions().timeZone;
  if (config.url === API_URL.REFRESH_SESSION.url) return config;

  const token = await freshToken();
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

// A failed request throws an error with the server's own message, ready to show in a toast
axios.interceptors.response.use(undefined, async (error) => {
  const { response, config } = error;

  // The server no longer accepts this login
  if (response?.status === 401 && config.headers.Authorization) clearSession();

  // The assistant's answers are streams, so its errors are too
  const data = response?.data instanceof ReadableStream ? await new Response(response.data).json() : response?.data;
  const message = data?.error ?? "Couldn't reach the server. Check your connection and try again.";
  throw new Error(message, { cause: error });
});
