import axios from "axios";

import { API_URL } from "@/constants/API";

export async function linkPortalUser() {
  const res = await axios({
    url: API_URL.LINK_PORTAL_USER.url,
    method: API_URL.LINK_PORTAL_USER.type,
  });
  return res.data;
}

export async function fetchPortalProjects() {
  const res = await axios({
    url: API_URL.GET_PORTAL_PROJECTS.url,
    method: API_URL.GET_PORTAL_PROJECTS.type,
  });
  return res.data;
}

export async function fetchPortalActivities() {
  const res = await axios({
    url: API_URL.GET_PORTAL_ACTIVITIES.url,
    method: API_URL.GET_PORTAL_ACTIVITIES.type,
  });
  return res.data;
}
