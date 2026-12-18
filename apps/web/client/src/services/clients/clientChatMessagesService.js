import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchClientChatMessages(clientId) {
  const res = await axios({
    url: API_URL.GET_CLIENT_MESSAGES.url,
    method: API_URL.GET_CLIENT_MESSAGES.type,
    params: { client_id: clientId },
  });
  return res.data;
}

export async function createClientChatMessage(clientId, body) {
  await axios({
    url: API_URL.CREATE_CLIENT_MESSAGE.url,
    method: API_URL.CREATE_CLIENT_MESSAGE.type,
    data: { client_id: clientId, body },
  });
}

export async function updateClientChatMessage(id, body) {
  await axios({
    url: `${API_URL.UPDATE_CLIENT_MESSAGE.url}/${id}`,
    method: API_URL.UPDATE_CLIENT_MESSAGE.type,
    data: { body },
  });
}

export async function deleteClientChatMessage(id) {
  await axios({
    url: `${API_URL.DELETE_CLIENT_MESSAGE.url}/${id}`,
    method: API_URL.DELETE_CLIENT_MESSAGE.type,
  });
}
