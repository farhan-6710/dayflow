import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchTasks() {
  const res = await axios({
    url: API_URL.GET_TASKS.url,
    method: API_URL.GET_TASKS.type,
  });
  return res.data;
}

export async function createTask(input) {
  const res = await axios({
    url: API_URL.CREATE_TASK.url,
    method: API_URL.CREATE_TASK.type,
    data: input,
  });
  return res.data;
}

export async function updateTask(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_TASK.url}/${id}`,
    method: API_URL.UPDATE_TASK.type,
    data: input,
  });
  return res.data;
}

// Save the order of these tasks, first to last
export async function reorderTasks(ids) {
  await axios({
    url: API_URL.REORDER_TASKS.url,
    method: API_URL.REORDER_TASKS.type,
    data: { ids },
  });
}

export async function deleteTask(id) {
  await axios({
    url: `${API_URL.DELETE_TASK.url}/${id}`,
    method: API_URL.DELETE_TASK.type,
  });
}
