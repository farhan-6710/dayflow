import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the unread notifications
export async function fetchNotifications() {
  const res = await axios({
    url: API_URL.GET_NOTIFICATIONS.url,
    method: API_URL.GET_NOTIFICATIONS.type,
  });
  return res.data;
}

// Get how many notifications are unread, for the bell
export async function fetchUnreadNotifications() {
  const res = await axios({
    url: API_URL.GET_UNREAD_NOTIFICATIONS.url,
    method: API_URL.GET_UNREAD_NOTIFICATIONS.type,
  });
  return res.data;
}

// Mark a notification as read
export async function markNotificationRead(id) {
  const res = await axios({
    url: `${API_URL.MARK_NOTIFICATION_READ.url}/${id}`,
    method: API_URL.MARK_NOTIFICATION_READ.type,
  });
  return res.data;
}
