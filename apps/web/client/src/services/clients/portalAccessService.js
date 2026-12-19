import axios from "axios";

import { API_URL } from "@/constants/API";

// Let a client sign in to the client portal
export async function givePortalAccess(id, payload) {
  const res = await axios({
    url: `${API_URL.GIVE_PORTAL_ACCESS.url}/${id}/portal-access`,
    method: API_URL.GIVE_PORTAL_ACCESS.type,
    data: payload,
  });
  return res.data;
}

// Take portal access away
export async function removePortalAccess(id) {
  const res = await axios({
    url: `${API_URL.REMOVE_PORTAL_ACCESS.url}/${id}/portal-access`,
    method: API_URL.REMOVE_PORTAL_ACCESS.type,
  });
  return res.data;
}
