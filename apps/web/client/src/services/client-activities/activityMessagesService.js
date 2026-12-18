import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchActivityMessages(projectId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITY_MESSAGES.url,
    method: API_URL.GET_ACTIVITY_MESSAGES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

export async function createActivityMessage(payload) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_MESSAGE.url,
    method: API_URL.CREATE_ACTIVITY_MESSAGE.type,
    data: payload,
  });
  return res.data;
}
