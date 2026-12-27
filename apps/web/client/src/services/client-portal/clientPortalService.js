import axios from "axios";

import { API_URL } from "@/constants/API";

// Check if the user is someone's client, and connect them the first time
export async function checkPortalAccess() {
  const res = await axios({
    url: API_URL.CHECK_PORTAL_ACCESS.url,
    method: API_URL.CHECK_PORTAL_ACCESS.type,
  });
  return res.data;
}

// Get the projects shared with this client
export async function fetchPortalProjects() {
  const res = await axios({
    url: API_URL.GET_PORTAL_PROJECTS.url,
    method: API_URL.GET_PORTAL_PROJECTS.type,
  });
  return res.data;
}

// Get the activities on those projects
export async function fetchPortalActivities() {
  const res = await axios({
    url: API_URL.GET_PORTAL_ACTIVITIES.url,
    method: API_URL.GET_PORTAL_ACTIVITIES.type,
  });
  return res.data;
}

// Get the freelancer's tasks on one of those projects, to read
export async function fetchPortalTasksByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_PORTAL_TASKS.url,
    method: API_URL.GET_PORTAL_TASKS.type,
    params: { project_id: projectId },
  });
  return res.data;
}
