import axios from "axios";

import { API_URL } from "@/constants/API";
import { deleteClientActivityCall, updateClientActivityCallStatus } from "@/services/client-activities/clientActivityCallsService";
import {
  deleteClientActivityMeeting,
  updateClientActivityMeetingStatus,
} from "@/services/client-activities/clientActivityMeetingsService";
import { deleteClientActivityTask, updateClientActivityTaskStatus } from "@/services/client-activities/clientActivityTasksService";

// Get the tasks, meetings and calls of one project
export async function fetchActivitiesByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Get the tasks, meetings and calls of every project of one client
export async function fetchActivitiesByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { client_id: clientId },
  });
  return res.data;
}

// Count the open items on the user's own projects
export async function fetchOpenActivityCounts() {
  const res = await axios({
    url: API_URL.GET_OPEN_ACTIVITIES_COUNT.url,
    method: API_URL.GET_OPEN_ACTIVITIES_COUNT.type,
  });
  return res.data;
}

// Change only the status. Each kind of activity has its own address
export async function updateActivityStatus(kind, id, status) {
  if (kind === "task") await updateClientActivityTaskStatus(id, status);
  if (kind === "meeting") await updateClientActivityMeetingStatus(id, status);
  if (kind === "call") await updateClientActivityCallStatus(id, status);
}

export async function deleteActivity(kind, id) {
  if (kind === "task") await deleteClientActivityTask(id);
  if (kind === "meeting") await deleteClientActivityMeeting(id);
  if (kind === "call") await deleteClientActivityCall(id);
}
