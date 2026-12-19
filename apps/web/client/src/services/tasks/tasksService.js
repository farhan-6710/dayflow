import axios from "axios";

import { API_URL } from "@/constants/API";

// Get all tasks
export async function fetchTasks() {
  const res = await axios({
    url: API_URL.GET_TASKS.url,
    method: API_URL.GET_TASKS.type,
  });
  return res.data;
}

// Add a task
export async function createTask(payload) {
  const res = await axios({
    url: API_URL.CREATE_TASK.url,
    method: API_URL.CREATE_TASK.type,
    data: payload,
  });
  return res.data;
}

// Change a task
export async function updateTask(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_TASK.url}/${id}`,
    method: API_URL.UPDATE_TASK.type,
    data: payload,
  });
  return res.data;
}

// Save the order after dragging
// ids: every id in the new order, first to last
export async function reorderTasks(ids) {
  const res = await axios({
    url: API_URL.REORDER_TASKS.url,
    method: API_URL.REORDER_TASKS.type,
    data: { ids },
  });
  return res.data;
}

// Delete a task
export async function deleteTask(id) {
  const res = await axios({
    url: `${API_URL.DELETE_TASK.url}/${id}`,
    method: API_URL.DELETE_TASK.type,
  });
  return res.data;
}
