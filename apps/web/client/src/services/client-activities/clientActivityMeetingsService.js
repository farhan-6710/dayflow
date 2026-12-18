import axios from "axios";

import { API_URL } from "@/constants/API";

// The form's fields under the names the API uses
const toPayload = (input) => ({
  title: input.title.trim(),
  description: input.description?.trim() || null,
  status: input.status,
  from_date: input.fromDate,
  from_time: input.fromTime,
  to_date: input.toDate,
  to_time: input.toTime,
  venue: input.venue,
});

export async function createClientActivityMeeting(projectId, raisedBy, input) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_MEETING.url,
    method: API_URL.CREATE_ACTIVITY_MEETING.type,
    data: { project_id: projectId, raised_by: raisedBy, ...toPayload(input) },
  });
  return res.data;
}

export async function updateClientActivityMeeting(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MEETING.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MEETING.type,
    data: toPayload(input),
  });
  return res.data;
}

export async function updateClientActivityMeetingStatus(id, status) {
  await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MEETING_STATUS.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MEETING_STATUS.type,
    data: { status },
  });
}

export async function deleteClientActivityMeeting(id) {
  await axios({
    url: `${API_URL.DELETE_ACTIVITY_MEETING.url}/${id}`,
    method: API_URL.DELETE_ACTIVITY_MEETING.type,
  });
}
