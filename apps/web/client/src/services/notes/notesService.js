import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchNotes() {
  const res = await axios({
    url: API_URL.GET_NOTES.url,
    method: API_URL.GET_NOTES.type,
  });
  return res.data;
}

export async function fetchNotesByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_NOTES.url,
    method: API_URL.GET_NOTES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Null when it does not exist
export async function fetchNoteById(id) {
  const res = await axios({
    url: `${API_URL.GET_NOTE.url}/${id}`,
    method: API_URL.GET_NOTE.type,
  });
  return res.data;
}

export async function createNote(payload) {
  const res = await axios({
    url: API_URL.CREATE_NOTE.url,
    method: API_URL.CREATE_NOTE.type,
    data: payload,
  });
  return res.data;
}

export async function updateNote(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_NOTE.url}/${id}`,
    method: API_URL.UPDATE_NOTE.type,
    data: payload,
  });
  return res.data;
}

// ids: every id in the new order, first to last
export async function reorderNotes(ids) {
  const res = await axios({
    url: API_URL.REORDER_NOTES.url,
    method: API_URL.REORDER_NOTES.type,
    data: { ids },
  });
  return res.data;
}

export async function deleteNote(id) {
  const res = await axios({
    url: `${API_URL.DELETE_NOTE.url}/${id}`,
    method: API_URL.DELETE_NOTE.type,
  });
  return res.data;
}
