import axios from "axios";
import { endOfDay, startOfDay } from "date-fns";

import { API_URL } from "@/constants/API";

export async function fetchUnreadNotifications() {
  const res = await axios({
    url: API_URL.GET_NOTIFICATIONS.url,
    method: API_URL.GET_NOTIFICATIONS.type,
  });
  return res.data;
}

export async function countUnreadNotifications() {
  const res = await axios({
    url: API_URL.GET_NOTIFICATIONS_COUNT.url,
    method: API_URL.GET_NOTIFICATIONS_COUNT.type,
  });
  return res.data.count;
}

// Whether this reminder already alerted during the user's local day
export async function hasReminderNotificationToday(reminderId) {
  const res = await axios({
    url: API_URL.GET_REMINDER_SENT.url,
    method: API_URL.GET_REMINDER_SENT.type,
    params: {
      reminder_id: reminderId,
      from: startOfDay(new Date()).toISOString(),
      to: endOfDay(new Date()).toISOString(),
    },
  });
  return res.data.sent;
}

export async function createNotification(input) {
  await axios({
    url: API_URL.CREATE_NOTIFICATION.url,
    method: API_URL.CREATE_NOTIFICATION.type,
    data: input,
  });
}

export async function markNotificationRead(id) {
  await axios({
    url: `${API_URL.MARK_NOTIFICATION_READ.url}/${id}`,
    method: API_URL.MARK_NOTIFICATION_READ.type,
  });
}
