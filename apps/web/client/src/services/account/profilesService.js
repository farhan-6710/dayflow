import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchProfile() {
  const res = await axios({
    url: API_URL.GET_PROFILE.url,
    method: API_URL.GET_PROFILE.type,
  });
  return res.data;
}

export async function updateProfile(payload) {
  const res = await axios({
    url: API_URL.UPDATE_PROFILE.url,
    method: API_URL.UPDATE_PROFILE.type,
    data: payload,
  });
  return res.data;
}
