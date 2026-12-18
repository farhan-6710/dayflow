import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchNoteReferenceLinks(noteId) {
  const res = await axios({
    url: API_URL.GET_NOTE_LINKS.url,
    method: API_URL.GET_NOTE_LINKS.type,
    params: { note_id: noteId },
  });
  return res.data;
}

export async function createNoteReferenceLink(noteId, input) {
  const res = await axios({
    url: API_URL.CREATE_NOTE_LINK.url,
    method: API_URL.CREATE_NOTE_LINK.type,
    data: { note_id: noteId, ...input },
  });
  return res.data;
}

export async function updateNoteReferenceLink(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_NOTE_LINK.url}/${id}`,
    method: API_URL.UPDATE_NOTE_LINK.type,
    data: input,
  });
  return res.data;
}

export async function deleteNoteReferenceLink(id) {
  await axios({
    url: `${API_URL.DELETE_NOTE_LINK.url}/${id}`,
    method: API_URL.DELETE_NOTE_LINK.type,
  });
}
