import axios from "axios";

import { API_URL } from "@/constants/API";

export async function requestPasswordReset(payload) {
  const res = await axios({
    url: API_URL.REQUEST_PASSWORD_RESET.url,
    method: API_URL.REQUEST_PASSWORD_RESET.type,
    data: payload,
  });
  return res.data;
}

export async function updatePassword(payload) {
  const res = await axios({
    url: API_URL.UPDATE_PASSWORD.url,
    method: API_URL.UPDATE_PASSWORD.type,
    data: payload,
  });
  return res.data;
}

export async function updateEmail(payload) {
  const res = await axios({
    url: API_URL.UPDATE_EMAIL.url,
    method: API_URL.UPDATE_EMAIL.type,
    data: payload,
  });
  return res.data;
}
