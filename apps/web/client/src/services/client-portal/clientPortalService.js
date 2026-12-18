import axios from "axios";

import { API_URL } from "@/constants/API";

// True when the signed-in user is someone's client. Connects them to every client with their email and access on
export async function linkClientPortalUser() {
  const res = await axios({
    url: API_URL.LINK_PORTAL_USER.url,
    method: API_URL.LINK_PORTAL_USER.type,
  });
  return res.data.is_client;
}

// The projects shared with the signed-in client, from every freelancer
export async function fetchPortalProjects() {
  const res = await axios({
    url: API_URL.GET_PORTAL_PROJECTS.url,
    method: API_URL.GET_PORTAL_PROJECTS.type,
  });
  return res.data;
}

// Every activity on the shared projects. Never the user's own workspace projects
export async function fetchPortalActivities() {
  const res = await axios({
    url: API_URL.GET_PORTAL_ACTIVITIES.url,
    method: API_URL.GET_PORTAL_ACTIVITIES.type,
  });
  return res.data;
}
