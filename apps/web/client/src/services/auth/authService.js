import axios from "axios";

import { API_URL } from "@/constants/API";

// Sign in with email and password
export async function login(account) {
  const res = await axios({
    url: API_URL.LOGIN.url,
    method: API_URL.LOGIN.type,
    data: account,
  });
  return res.data;
}

// Create an account
export async function signup(account) {
  const res = await axios({
    url: API_URL.SIGNUP.url,
    method: API_URL.SIGNUP.type,
    data: account,
  });
  return res.data;
}

// Get the address of Google's sign-in page
export async function startGoogleLogin(options) {
  const res = await axios({
    url: API_URL.START_GOOGLE_LOGIN.url,
    method: API_URL.START_GOOGLE_LOGIN.type,
    data: options,
  });
  return res.data;
}

// Trade the code from Google or an email link for a session
export async function exchangeCode(codes) {
  const res = await axios({
    url: API_URL.EXCHANGE_CODE.url,
    method: API_URL.EXCHANGE_CODE.type,
    data: codes,
  });
  return res.data;
}

// Get a new login token before the old one runs out
export async function refreshSession(session) {
  const res = await axios({
    url: API_URL.REFRESH_SESSION.url,
    method: API_URL.REFRESH_SESSION.type,
    data: session,
  });
  return res.data;
}

// Sign out on this device
export async function logout() {
  const res = await axios({
    url: API_URL.LOGOUT.url,
    method: API_URL.LOGOUT.type,
  });
  return res.data;
}

// Get the signed-in user
export async function fetchUser() {
  const res = await axios({
    url: API_URL.GET_USER.url,
    method: API_URL.GET_USER.type,
  });
  return res.data;
}
