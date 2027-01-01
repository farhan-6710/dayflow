import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the tasks and meetings of all the user's projects from one day to another, for My Calendar
export async function fetchActivitiesByDates(from, to) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { from, to },
  });
  return res.data;
}

// Get the tasks and meetings of one project
export async function fetchActivitiesByProjectId(projectId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { project_id: projectId },
  });
  return res.data;
}

// Get the tasks and meetings of one client
export async function fetchActivitiesByClientId(clientId) {
  const res = await axios({
    url: API_URL.GET_ACTIVITIES.url,
    method: API_URL.GET_ACTIVITIES.type,
    params: { client_id: clientId },
  });
  return res.data;
}

// Add a task to a client project
export async function createActivityTask(task) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_TASK.url,
    method: API_URL.CREATE_ACTIVITY_TASK.type,
    data: task,
  });
  return res.data;
}

// Change a task
export async function updateActivityTask(id, task) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_TASK.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_TASK.type,
    data: task,
  });
  return res.data;
}

// Add a meeting to a client project
export async function createActivityMeeting(meeting) {
  const res = await axios({
    url: API_URL.CREATE_ACTIVITY_MEETING.url,
    method: API_URL.CREATE_ACTIVITY_MEETING.type,
    data: meeting,
  });
  return res.data;
}

// Change a meeting
export async function updateActivityMeeting(id, meeting) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_MEETING.url}/${id}`,
    method: API_URL.UPDATE_ACTIVITY_MEETING.type,
    data: meeting,
  });
  return res.data;
}

// Complete or reopen a task or meeting
// kind: "task" or "meeting"
export async function updateActivityStatus(kind, id, activity) {
  const res = await axios({
    url: `${API_URL.UPDATE_ACTIVITY_STATUS.url}/${kind}s/${id}`,
    method: API_URL.UPDATE_ACTIVITY_STATUS.type,
    data: activity,
  });
  return res.data;
}

// Delete a task or meeting
// kind: "task" or "meeting"
export async function deleteActivity(kind, id) {
  const res = await axios({
    url: `${API_URL.DELETE_ACTIVITY.url}/${kind}s/${id}`,
    method: API_URL.DELETE_ACTIVITY.type,
  });
  return res.data;
}
