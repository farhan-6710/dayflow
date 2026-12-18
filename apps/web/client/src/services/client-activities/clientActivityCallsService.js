import axios from "axios";

import { API_URL } from "@/constants/API";

// The form's fields under the names the API uses
const toPayload = (input) => ({
  title: input.title.trim(),
  description: input.description?.trim() || null,
  status: input.status,
  start_date: input.startDate,
  start_time: input.startTime,
  duration_minutes: input.durationMinutes,
});

export async function createClientActivityCall(projectId, raisedBy, input) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_CALL.url,
    method: API_URL.CREATE_ACTIVITY_CALL.type,
    data: { project_id: projectId, raised_by: raisedBy, ...toPayload(input) },
  });
  return res.data;
}

export async function updateClientActivityCall(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_CALL.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_CALL.type,
    data: toPayload(input),
  });
  return res.data;
}

export async function updateClientActivityCallStatus(id, status) {
  await axios({
    url: `${API_URL.UPDATE_ACTIVITY_CALL_STATUS.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_CALL_STATUS.type,
    data: { status },
  });
}

export async function deleteClientActivityCall(id) {
  await axios({
    url: `${API_URL.DELETE_ACTIVITY_CALL.url}/${id}`,
    method: API_URL.DELETE_ACTIVITY_CALL.type,
  });
}
