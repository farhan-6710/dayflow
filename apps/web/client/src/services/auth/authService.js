import axios from "axios";

import { API_URL } from "@/constants/API";

export async function login(payload) {
  const res = await axios({
    url: API_URL.LOGIN.url,
    method: API_URL.LOGIN.type,
    data: payload,
  });
  return res.data;
}

export async function signup(payload) {
  const res = await axios({
    url: API_URL.SIGNUP.url,
    method: API_URL.SIGNUP.type,
    data: payload,
  });
  return res.data;
}

export async function startGoogleLogin(payload) {
  const res = await axios({
    url: API_URL.START_GOOGLE_LOGIN.url,
    method: API_URL.START_GOOGLE_LOGIN.type,
    data: payload,
  });
  return res.data;
}

export async function exchangeCode(payload) {
  const res = await axios({
    url: API_URL.EXCHANGE_CODE.url,
    method: API_URL.EXCHANGE_CODE.type,
    data: payload,
  });
  return res.data;
}

export async function refreshSession(payload) {
  const res = await axios({
    url: API_URL.REFRESH_SESSION.url,
    method: API_URL.REFRESH_SESSION.type,
    data: payload,
  });
  return res.data;
}

export async function logout() {
  const res = await axios({
    url: API_URL.LOGOUT.url,
    method: API_URL.LOGOUT.type,
  });
  return res.data;
}

export async function fetchUser() {
  const res = await axios({
    url: API_URL.GET_USER.url,
    method: API_URL.GET_USER.type,
  });
  return res.data;
}
