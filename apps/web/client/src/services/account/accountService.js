import axios from "axios";

import { API_URL } from "@/constants/API";

// Email a link to choose a new password
export async function requestPasswordReset(payload) {
  const res = await axios({
    url: API_URL.REQUEST_PASSWORD_RESET.url,
    method: API_URL.REQUEST_PASSWORD_RESET.type,
    data: payload,
  });
  return res.data;
}

// Set a new password
export async function updatePassword(payload) {
  const res = await axios({
    url: API_URL.UPDATE_PASSWORD.url,
    method: API_URL.UPDATE_PASSWORD.type,
    data: payload,
  });
  return res.data;
}

// Ask to change the login email
export async function updateEmail(payload) {
  const res = await axios({
    url: API_URL.UPDATE_EMAIL.url,
    method: API_URL.UPDATE_EMAIL.type,
    data: payload,
  });
  return res.data;
}
