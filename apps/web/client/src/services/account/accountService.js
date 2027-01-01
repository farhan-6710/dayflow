import axios from "axios";

import { API_URL } from "@/constants/API";

// Email a link to choose a new password
export async function requestPasswordReset(account) {
  const res = await axios({
    url: API_URL.REQUEST_PASSWORD_RESET.url,
    method: API_URL.REQUEST_PASSWORD_RESET.type,
    data: account,
  });
  return res.data;
}

// Set a new password
export async function updatePassword(account) {
  const res = await axios({
    url: API_URL.UPDATE_PASSWORD.url,
    method: API_URL.UPDATE_PASSWORD.type,
    data: account,
  });
  return res.data;
}

// Ask to change the login email
export async function updateEmail(account) {
  const res = await axios({
    url: API_URL.UPDATE_EMAIL.url,
    method: API_URL.UPDATE_EMAIL.type,
    data: account,
  });
  return res.data;
}

// Delete the account for good
export async function deleteAccount(account) {
  const res = await axios({
    url: API_URL.DELETE_ACCOUNT.url,
    method: API_URL.DELETE_ACCOUNT.type,
    data: account,
  });
  return res.data;
}
