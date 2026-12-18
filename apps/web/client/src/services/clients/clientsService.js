import axios from "axios";

import { API_URL } from "@/constants/API";

// The form's fields under the names the API uses. An empty field is saved as null
const toPayload = (form) => ({
  company_name: form.companyName.trim(),
  client_name: form.clientName.trim() || null,
  mobile_number: form.mobileNumber.trim() || null,
  email: form.email.trim() || null,
  secondary_contact_name: form.secondaryContactName.trim() || null,
  secondary_contact_number: form.secondaryContactNumber.trim() || null,
  website_url: form.websiteUrl.trim() || null,
  is_active: form.isActive,
});

export async function fetchClients() {
  const res = await axios({
    url: API_URL.GET_CLIENTS.url,
    method: API_URL.GET_CLIENTS.type,
  });
  return res.data;
}

// Null when it does not exist
export async function fetchClientById(id) {
  const res = await axios({
    url: `${API_URL.GET_CLIENT.url}/${id}`,
    method: API_URL.GET_CLIENT.type,
  });
  return res.data;
}

export async function createClient(form) {
  const res = await axios({
    url: API_URL.CREATE_CLIENT.url,
    method: API_URL.CREATE_CLIENT.type,
    data: toPayload(form),
  });
  return res.data;
}

export async function updateClient(id, form) {
  const res = await axios({
    url: `${API_URL.UPDATE_CLIENT.url}/${id}`,
    method: API_URL.UPDATE_CLIENT.type,
    data: toPayload(form),
  });
  return res.data;
}

export async function deleteClient(id) {
  await axios({
    url: `${API_URL.DELETE_CLIENT.url}/${id}`,
    method: API_URL.DELETE_CLIENT.type,
  });
}
