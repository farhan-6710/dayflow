import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchProjects() {
  const res = await axios({
    url: API_URL.GET_PROJECTS.url,
    method: API_URL.GET_PROJECTS.type,
  });
  return res.data;
}

export async function fetchProjectsByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_PROJECTS.url,
    method: API_URL.GET_PROJECTS.type,
    params: { client_id: clientId },
  });
  return res.data;
}

// Null when it does not exist
export async function fetchProjectById(id) {
  const res = await axios({
    url: `${API_URL.GET_PROJECT.url}/${id}`,
    method: API_URL.GET_PROJECT.type,
  });
  return res.data;
}

export async function createProject(input) {
  const res = await axios({
    url: API_URL.CREATE_PROJECT.url,
    method: API_URL.CREATE_PROJECT.type,
    data: input,
  });
  return res.data;
}

export async function updateProject(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT.url}/${id}`,
    method: API_URL.UPDATE_PROJECT.type,
    data: input,
  });
  return res.data;
}

export async function updateProjectStatus(id, isActive) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT_STATUS.url}/${id}`,
    method: API_URL.UPDATE_PROJECT_STATUS.type,
    data: { is_active: isActive },
  });
  return res.data;
}

// Save the order of these projects, first to last
export async function reorderProjects(ids) {
  await axios({
    url: API_URL.REORDER_PROJECTS.url,
    method: API_URL.REORDER_PROJECTS.type,
    data: { ids },
  });
}

export async function deleteProject(id) {
  await axios({
    url: `${API_URL.DELETE_PROJECT.url}/${id}`,
    method: API_URL.DELETE_PROJECT.type,
  });
}
