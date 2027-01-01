import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the chat of a project
export async function fetchActivityMessages(projectId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITY_MESSAGES.url,
    method: API_URL.GET_ACTIVITY_MESSAGES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Send a chat message
export async function createActivityMessage(message) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_MESSAGE.url,
    method: API_URL.CREATE_ACTIVITY_MESSAGE.type,
    data: message,
  });
  return res.data;
}

// Change the text of an own message
export async function updateActivityMessage(id, message) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MESSAGE.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MESSAGE.type,
    data: message,
  });
  return res.data;
}

// Add or remove a reaction
export async function reactToActivityMessage(id, reaction) {
  const res = await axios({
    url: `${API_URL.REACT_TO_ACTIVITY_MESSAGE.url}/${id}/reaction`,
    method: API_URL.REACT_TO_ACTIVITY_MESSAGE.type,
    data: reaction,
  });
  return res.data;
}

// Delete an own message
export async function deleteActivityMessage(id) {
  const res = await axios({
    url: `${API_URL.DELETE_ACTIVITY_MESSAGE.url}/${id}`,
    method: API_URL.DELETE_ACTIVITY_MESSAGE.type,
  });
  return res.data;
}
