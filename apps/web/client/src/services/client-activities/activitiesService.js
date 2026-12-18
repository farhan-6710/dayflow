import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchActivitiesByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

export async function fetchActivitiesByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { client_id: clientId },
  });
  return res.data;
}

export async function fetchOpenActivitiesCount() {
  const res = await axios({
    url: API_URL.GET_OPEN_ACTIVITIES_COUNT.url,
    method: API_URL.GET_OPEN_ACTIVITIES_COUNT.type,
  });
  return res.data;
}

export async function createActivityTask(payload) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_TASK.url,
    method: API_URL.CREATE_ACTIVITY_TASK.type,
    data: payload,
  });
  return res.data;
}

export async function updateActivityTask(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_TASK.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_TASK.type,
    data: payload,
  });
  return res.data;
}

export async function createActivityMeeting(payload) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_MEETING.url,
    method: API_URL.CREATE_ACTIVITY_MEETING.type,
    data: payload,
  });
  return res.data;
}

export async function updateActivityMeeting(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MEETING.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MEETING.type,
    data: payload,
  });
  return res.data;
}

export async function createActivityCall(payload) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_CALL.url,
    method: API_URL.CREATE_ACTIVITY_CALL.type,
    data: payload,
  });
  return res.data;
}

export async function updateActivityCall(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_CALL.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_CALL.type,
    data: payload,
  });
  return res.data;
}

// kind: "task", "meeting" or "call"
export async function updateActivityStatus(kind, id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_STATUS.url}/${kind}s/${id}`,
    method: API_URL.UPDATE_ACTIVITY_STATUS.type,
    data: payload,
  });
  return res.data;
}

// kind: "task", "meeting" or "call"
export async function deleteActivity(kind, id) {
  const res = await axios({
    url: `${API_URL.DELETE_ACTIVITY.url}/${kind}s/${id}`,
    method: API_URL.DELETE_ACTIVITY.type,
  });
  return res.data;
}
