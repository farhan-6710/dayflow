import axios from "axios";

import { API_URL } from "@/constants/API";

// Ask the assistant. The answer comes back in pieces
// Returns a stream, so the answer shows while it is being written
export async function askAssistant(question) {
  const res = await axios({
    url: API_URL.ASK_ASSISTANT.url,
    method: API_URL.ASK_ASSISTANT.type,
    data: question,
    responseType: "stream",
    adapter: "fetch",
  });
  return res.data;
}
