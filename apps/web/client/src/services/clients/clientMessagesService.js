import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchClientMessages(clientId) {
  const res = await axios({
    url: API_URL.GET_CLIENT_MESSAGES.url,
    method: API_URL.GET_CLIENT_MESSAGES.type,
    params: { client_id: clientId },
  });
  return res.data;
}

export async function createClientMessage(payload) {
  const res = await axios({
    url: API_URL.CREATE_CLIENT_MESSAGE.url,
    method: API_URL.CREATE_CLIENT_MESSAGE.type,
    data: payload,
  });
  return res.data;
}

export async function updateClientMessage(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_CLIENT_MESSAGE.url}/${id}`,
    method: API_URL.UPDATE_CLIENT_MESSAGE.type,
    data: payload,
  });
  return res.data;
}

export async function deleteClientMessage(id) {
  const res = await axios({
    url: `${API_URL.DELETE_CLIENT_MESSAGE.url}/${id}`,
    method: API_URL.DELETE_CLIENT_MESSAGE.type,
  });
  return res.data;
}
