import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchUserSettings() {
  const res = await axios({
    url: API_URL.GET_SETTINGS.url,
    method: API_URL.GET_SETTINGS.type,
  });
  return res.data;
}

export async function saveUserSettings(payload) {
  const res = await axios({
    url: API_URL.UPDATE_SETTINGS.url,
    method: API_URL.UPDATE_SETTINGS.type,
    data: payload,
  });
  return res.data;
}
