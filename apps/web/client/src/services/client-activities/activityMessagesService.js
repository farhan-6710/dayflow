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

export async function updateActivityMessage(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MESSAGE.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MESSAGE.type,
    data: payload,
  });
  return res.data;
}

export async function reactToActivityMessage(id, payload) {
  const res = await axios({
    url: `${API_URL.REACT_TO_ACTIVITY_MESSAGE.url}/${id}/reaction`,
    method: API_URL.REACT_TO_ACTIVITY_MESSAGE.type,
    data: payload,
  });
  return res.data;
}

export async function deleteActivityMessage(id) {
  const res = await axios({
    url: `${API_URL.DELETE_ACTIVITY_MESSAGE.url}/${id}`,
    method: API_URL.DELETE_ACTIVITY_MESSAGE.type,
  });
  return res.data;
}
