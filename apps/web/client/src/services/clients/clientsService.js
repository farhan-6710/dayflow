import axios from "axios";

import { API_URL } from "@/constants/API";

// Get all clients
export async function fetchClients() {
  const res = await axios({
    url: API_URL.GET_CLIENTS.url,
    method: API_URL.GET_CLIENTS.type,
  });
  return res.data;
}

// Get one client
// Null when it does not exist
export async function fetchClientById(id) {
  const res = await axios({
    url: `${API_URL.GET_CLIENT.url}/${id}`,
    method: API_URL.GET_CLIENT.type,
  });
  return res.data;
}

// Add a client
export async function createClient(payload) {
  const res = await axios({
    url: API_URL.CREATE_CLIENT.url,
    method: API_URL.CREATE_CLIENT.type,
    data: payload,
  });
  return res.data;
}

// Change a client
export async function updateClient(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_CLIENT.url}/${id}`,
    method: API_URL.UPDATE_CLIENT.type,
    data: payload,
  });
  return res.data;
}

// Delete a client
export async function deleteClient(id) {
  const res = await axios({
    url: `${API_URL.DELETE_CLIENT.url}/${id}`,
    method: API_URL.DELETE_CLIENT.type,
  });
  return res.data;
}
