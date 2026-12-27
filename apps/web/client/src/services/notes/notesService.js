import axios from "axios";

import { API_URL } from "@/constants/API";

// Find notes for Flowy: the newest ones, and how many there are
export async function searchNotes(query) {
  const res = await axios({
    url: API_URL.SEARCH_NOTES.url,
    method: API_URL.SEARCH_NOTES.type,
    params: { query },
  });
  return res.data;
}

// Get the notes of one project
export async function fetchNotesByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_NOTES.url,
    method: API_URL.GET_NOTES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Get one note
// Null when it does not exist
export async function fetchNoteById(id) {
  const res = await axios({
    url: `${API_URL.GET_NOTE.url}/${id}`,
    method: API_URL.GET_NOTE.type,
  });
  return res.data;
}

// Add a note
export async function createNote(payload) {
  const res = await axios({
    url: API_URL.CREATE_NOTE.url,
    method: API_URL.CREATE_NOTE.type,
    data: payload,
  });
  return res.data;
}

// Change a note
export async function updateNote(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_NOTE.url}/${id}`,
    method: API_URL.UPDATE_NOTE.type,
    data: payload,
  });
  return res.data;
}

// Save the order after dragging
// ids: every id in the new order, first to last
export async function reorderNotes(ids) {
  const res = await axios({
    url: API_URL.REORDER_NOTES.url,
    method: API_URL.REORDER_NOTES.type,
    data: { ids },
  });
  return res.data;
}

// Delete a note
export async function deleteNote(id) {
  const res = await axios({
    url: `${API_URL.DELETE_NOTE.url}/${id}`,
    method: API_URL.DELETE_NOTE.type,
  });
  return res.data;
}
