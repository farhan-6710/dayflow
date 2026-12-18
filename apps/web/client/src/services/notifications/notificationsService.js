import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchUnreadNotifications() {
  const res = await axios({
    url: API_URL.GET_NOTIFICATIONS.url,
    method: API_URL.GET_NOTIFICATIONS.type,
  });
  return res.data;
}

export async function fetchUnreadNotificationsCount() {
  const res = await axios({
    url: API_URL.GET_NOTIFICATIONS_COUNT.url,
    method: API_URL.GET_NOTIFICATIONS_COUNT.type,
  });
  return res.data;
}

// Whether a reminder already alerted between two times
export async function fetchReminderSent(params) {
  const res = await axios({
    url: API_URL.GET_REMINDER_SENT.url,
    method: API_URL.GET_REMINDER_SENT.type,
    params,
  });
  return res.data;
}

export async function createNotification(payload) {
  const res = await axios({
    url: API_URL.CREATE_NOTIFICATION.url,
    method: API_URL.CREATE_NOTIFICATION.type,
    data: payload,
  });
  return res.data;
}

export async function markNotificationRead(id) {
  const res = await axios({
    url: `${API_URL.MARK_NOTIFICATION_READ.url}/${id}`,
    method: API_URL.MARK_NOTIFICATION_READ.type,
  });
  return res.data;
}
