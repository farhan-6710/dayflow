import axios from "axios";

import { API_URL } from "@/constants/API";

// Get all projects
export async function fetchProjects() {
  const res = await axios({
    url: API_URL.GET_PROJECTS.url,
    method: API_URL.GET_PROJECTS.type,
  });
  return res.data;
}

// Get the projects of one client
export async function fetchProjectsByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_PROJECTS.url,
    method: API_URL.GET_PROJECTS.type,
    params: { client_id: clientId },
  });
  return res.data;
}

// Get one project
// Null when it does not exist
export async function fetchProjectById(id) {
  const res = await axios({
    url: `${API_URL.GET_PROJECT.url}/${id}`,
    method: API_URL.GET_PROJECT.type,
  });
  return res.data;
}

// Add a project
export async function createProject(payload) {
  const res = await axios({
    url: API_URL.CREATE_PROJECT.url,
    method: API_URL.CREATE_PROJECT.type,
    data: payload,
  });
  return res.data;
}

// Change a project
export async function updateProject(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT.url}/${id}`,
    method: API_URL.UPDATE_PROJECT.type,
    data: payload,
  });
  return res.data;
}

// Mark a project active or inactive
export async function updateProjectStatus(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT_STATUS.url}/${id}`,
    method: API_URL.UPDATE_PROJECT_STATUS.type,
    data: payload,
  });
  return res.data;
}

// Save the order after dragging
// ids: every id in the new order, first to last
export async function reorderProjects(ids) {
  const res = await axios({
    url: API_URL.REORDER_PROJECTS.url,
    method: API_URL.REORDER_PROJECTS.type,
    data: { ids },
  });
  return res.data;
}

// Delete a project
export async function deleteProject(id) {
  const res = await axios({
    url: `${API_URL.DELETE_PROJECT.url}/${id}`,
    method: API_URL.DELETE_PROJECT.type,
  });
  return res.data;
}
