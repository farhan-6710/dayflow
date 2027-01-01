import axios from "axios";

import { API_URL } from "@/constants/API";

// Get whether a Gemini API key is saved, and its last 4 characters
export async function fetchAssistantKey() {
  const res = await axios({
    url: API_URL.GET_ASSISTANT_KEY.url,
    method: API_URL.GET_ASSISTANT_KEY.type,
  });
  return res.data;
}

// Save the key, or replace it
export async function updateAssistantKey(assistantKey) {
  const res = await axios({
    url: API_URL.UPDATE_ASSISTANT_KEY.url,
    method: API_URL.UPDATE_ASSISTANT_KEY.type,
    data: { assistant_key: assistantKey },
  });
  return res.data;
}

// Remove the key
export async function deleteAssistantKey() {
  const res = await axios({
    url: API_URL.DELETE_ASSISTANT_KEY.url,
    method: API_URL.DELETE_ASSISTANT_KEY.type,
  });
  return res.data;
}
