import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the tasks due from one day to another, such as "2026-12-01" and "2026-12-31"
export async function fetchTasksByDates(from, to) {
  const res = await axios({
    url: API_URL.GET_TASKS.url,
    method: API_URL.GET_TASKS.type,
    params: { from, to },
  });
  return res.data;
}

// Get the tasks of one project
export async function fetchTasksByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_TASKS.url,
    method: API_URL.GET_TASKS.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Get the tasks of one client
export async function fetchTasksByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_TASKS.url,
    method: API_URL.GET_TASKS.type,
    params: { client_id: clientId },
  });
  return res.data;
}

// Find tasks for Flowy: the first ones, and how many there are
// status: a saved one, "open" or "overdue"
export async function searchTasks({ query, status, from, to }) {
  const res = await axios({
    url: API_URL.SEARCH_TASKS.url,
    method: API_URL.SEARCH_TASKS.type,
    params: { query, status, from, to },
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
