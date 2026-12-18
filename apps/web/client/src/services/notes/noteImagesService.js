import axios from "axios";

import { API_URL } from "@/constants/API";

export async function createNoteImage(file) {
  const res = await axios({
    url: API_URL.CREATE_NOTE_IMAGE.url,
    method: API_URL.CREATE_NOTE_IMAGE.type,
    data: file,
    headers: { "Content-Type": file.type },
  });
  return res.data;
}
