import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the links of a project
export async function fetchProjectLinks(projectId) {
  const res = await axios({
    url: API_URL.GET_PROJECT_LINKS.url,
    method: API_URL.GET_PROJECT_LINKS.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Add a link to a project
export async function createProjectLink(payload) {
  const res = await axios({
    url: API_URL.CREATE_PROJECT_LINK.url,
    method: API_URL.CREATE_PROJECT_LINK.type,
    data: payload,
  });
  return res.data;
}

// Change a link
export async function updateProjectLink(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT_LINK.url}/${id}`,
    method: API_URL.UPDATE_PROJECT_LINK.type,
    data: payload,
  });
  return res.data;
}

// Delete a link
export async function deleteProjectLink(id) {
  const res = await axios({
    url: `${API_URL.DELETE_PROJECT_LINK.url}/${id}`,
    method: API_URL.DELETE_PROJECT_LINK.type,
  });
  return res.data;
}
