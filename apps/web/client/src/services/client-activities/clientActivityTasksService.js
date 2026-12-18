import axios from "axios";

import { API_URL } from "@/constants/API";

// The form's fields under the names the API uses
const toPayload = (input) => ({
  title: input.title.trim(),
  description: input.description?.trim() || null,
  priority: input.priority,
  status: input.status,
  eta_date: input.etaDate,
  eta_time: input.etaTime,
});

export async function createClientActivityTask(projectId, raisedBy, input) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_TASK.url,
    method: API_URL.CREATE_ACTIVITY_TASK.type,
    data: { project_id: projectId, raised_by: raisedBy, ...toPayload(input) },
  });
  return res.data;
}

export async function updateClientActivityTask(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_TASK.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_TASK.type,
    data: toPayload(input),
  });
  return res.data;
}

export async function updateClientActivityTaskStatus(id, status) {
  await axios({
    url: `${API_URL.UPDATE_ACTIVITY_TASK_STATUS.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_TASK_STATUS.type,
    data: { status },
  });
}

export async function deleteClientActivityTask(id) {
  await axios({
    url: `${API_URL.DELETE_ACTIVITY_TASK.url}/${id}`,
    method: API_URL.DELETE_ACTIVITY_TASK.type,
  });
}
