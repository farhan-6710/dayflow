import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the signed-in user's name and picture
export async function fetchProfile() {
  const res = await axios({
    url: API_URL.GET_PROFILE.url,
    method: API_URL.GET_PROFILE.type,
  });
  return res.data;
}

// Save the name and picture
export async function updateProfile(payload) {
  const res = await axios({
    url: API_URL.UPDATE_PROFILE.url,
    method: API_URL.UPDATE_PROFILE.type,
    data: payload,
  });
  return res.data;
}
