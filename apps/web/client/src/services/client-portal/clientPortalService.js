import axios from "axios";

import { API_URL } from "@/constants/API";

// Check if the user is someone's client, and connect them the first time
export async function linkPortalUser() {
  const res = await axios({
    url: API_URL.LINK_PORTAL_USER.url,
    method: API_URL.LINK_PORTAL_USER.type,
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

// Get the freelancer's tasks on those projects, to read
export async function fetchPortalTasks() {
  const res = await axios({
    url: API_URL.GET_PORTAL_TASKS.url,
    method: API_URL.GET_PORTAL_TASKS.type,
  });
  return res.data;
}
