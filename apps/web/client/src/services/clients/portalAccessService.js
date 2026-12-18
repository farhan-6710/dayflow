import axios from "axios";

import { API_URL } from "@/constants/API";

// Saves only while the client still has the email that was confirmed, so access never goes to another address
export async function givePortalAccess(clientId, email) {
  await axios({
    url: `${API_URL.GIVE_PORTAL_ACCESS.url}/${clientId}/portal-access`,
    method: API_URL.GIVE_PORTAL_ACCESS.type,
    data: { email },
  });
}

export async function removePortalAccess(clientId) {
  await axios({
    url: `${API_URL.REMOVE_PORTAL_ACCESS.url}/${clientId}/portal-access`,
    method: API_URL.REMOVE_PORTAL_ACCESS.type,
  });
}
