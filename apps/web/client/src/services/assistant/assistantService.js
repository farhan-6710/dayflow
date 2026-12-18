import axios from "axios";

import { API_URL } from "@/constants/API";

// Returns a stream, so the answer shows while it is being written
export async function askAssistant(payload) {
  const res = await axios({
    url: API_URL.ASK_ASSISTANT.url,
    method: API_URL.ASK_ASSISTANT.type,
    data: payload,
    responseType: "stream",
    adapter: "fetch",
  });
  return res.data;
}
