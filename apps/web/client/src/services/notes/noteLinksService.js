import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the links of a note
export async function fetchNoteLinks(noteId) {
  const res = await axios({
    url: API_URL.GET_NOTE_LINKS.url,
    method: API_URL.GET_NOTE_LINKS.type,
    params: { note_id: noteId },
  });
  return res.data;
}

// Add a link to a note
export async function createNoteLink(payload) {
  const res = await axios({
    url: API_URL.CREATE_NOTE_LINK.url,
    method: API_URL.CREATE_NOTE_LINK.type,
    data: payload,
  });
  return res.data;
}

// Change a link
export async function updateNoteLink(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_NOTE_LINK.url}/${id}`,
    method: API_URL.UPDATE_NOTE_LINK.type,
    data: payload,
  });
  return res.data;
}

// Delete a link
export async function deleteNoteLink(id) {
  const res = await axios({
    url: `${API_URL.DELETE_NOTE_LINK.url}/${id}`,
    method: API_URL.DELETE_NOTE_LINK.type,
  });
  return res.data;
}
