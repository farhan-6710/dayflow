import axios from "axios";

import { API_URL } from "@/constants/API";

// Get all reminders
export async function fetchReminders() {
  const res = await axios({
    url: API_URL.GET_REMINDERS.url,
    method: API_URL.GET_REMINDERS.type,
  });
  return res.data;
}

// Add a reminder
export async function createReminder(payload) {
  const res = await axios({
    url: API_URL.CREATE_REMINDER.url,
    method: API_URL.CREATE_REMINDER.type,
    data: payload,
  });
  return res.data;
}

// Change a reminder
export async function updateReminder(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_REMINDER.url}/${id}`,
    method: API_URL.UPDATE_REMINDER.type,
    data: payload,
  });
  return res.data;
}

// Delete a reminder
export async function deleteReminder(id) {
  const res = await axios({
    url: `${API_URL.DELETE_REMINDER.url}/${id}`,
    method: API_URL.DELETE_REMINDER.type,
  });
  return res.data;
}
