import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the on/off settings
export async function fetchUserSettings() {
  const res = await axios({
    url: API_URL.GET_SETTINGS.url,
    method: API_URL.GET_SETTINGS.type,
  });
  return res.data;
}

// Save the on/off settings
export async function updateUserSettings(settings) {
  const res = await axios({
    url: API_URL.UPDATE_SETTINGS.url,
    method: API_URL.UPDATE_SETTINGS.type,
    data: settings,
  });
  return res.data;
}
