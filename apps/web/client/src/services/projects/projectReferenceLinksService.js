import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchProjectReferenceLinks(projectId) {
  const res = await axios({
    url: API_URL.GET_PROJECT_LINKS.url,
    method: API_URL.GET_PROJECT_LINKS.type,
    params: { project_id: projectId },
  });
  return res.data;
}

export async function createProjectReferenceLink(projectId, input) {
  const res = await axios({
    url: API_URL.CREATE_PROJECT_LINK.url,
    method: API_URL.CREATE_PROJECT_LINK.type,
    data: { project_id: projectId, ...input },
  });
  return res.data;
}

export async function updateProjectReferenceLink(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_PROJECT_LINK.url}/${id}`,
    method: API_URL.UPDATE_PROJECT_LINK.type,
    data: input,
  });
  return res.data;
}

export async function deleteProjectReferenceLink(id) {
  await axios({
    url: `${API_URL.DELETE_PROJECT_LINK.url}/${id}`,
    method: API_URL.DELETE_PROJECT_LINK.type,
  });
}
