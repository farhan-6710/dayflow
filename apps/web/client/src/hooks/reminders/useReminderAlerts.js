import { useEffect, useRef } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { endOfDay, startOfDay } from "date-fns";

import { useAuth } from "@/hooks/auth/useAuth";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { createNotification, fetchReminderSent } from "@/services/notifications/notificationsService";
import { fetchReminders } from "@/services/reminders/remindersService";
import { dayKeyForDate, isReminderActive, parseTimeToMinutes } from "@/utils/reminders/reminderSchedule";
import { serializeDateValue } from "@/utils/shared/dateValue";
import { showToast } from "@/utils/shared/showToast";

const CHECK_INTERVAL_MS = 60_000;

/**
 * Creates reminder notifications from the browser (the database stays unchanged, so
 * there is no server job). Runs across the whole workspace while a tab is open.
 */
export function useReminderAlerts() {
  const { user } = useAuth();
  const userId = user?.id;
  const queryClient = useQueryClient();
  const sentRef = useRef(new Set());

  // Check every minute if a reminder is due
  useEffect(() => {
    if (!userId) {
      return;
    }

    // Whether this reminder already alerted during the user's local day, perhaps in another tab
    async function wasSentToday(reminderId) {
      const now = new Date();
      const { sent } = await fetchReminderSent({
        reminder_id: reminderId,
        from: startOfDay(now).toISOString(),
        to: endOfDay(now).toISOString(),
      });
      return sent;
    }

    async function alertIfDue(reminder, dayStamp) {
      const sentKey = `${reminder.id}:${dayStamp}`;
      if (sentRef.current.has(sentKey) || (await wasSentToday(reminder.id))) {
        sentRef.current.add(sentKey);
        return;
      }
      sentRef.current.add(sentKey);
      await createNotification({
        notification_type: "reminder",
        title: reminder.title,
        message: reminder.description?.trim() || `Reminder at ${reminder.reminder_time}.`,
        related_id: reminder.id,
      });
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.NOTIFICATIONS });
      showToast("info", `Reminder: ${reminder.title}`, { description: `Set for ${reminder.reminder_time}` });
    }

    async function check() {
      try {
        const now = new Date();
        const minutes = now.getHours() * 60 + now.getMinutes();
        const reminders = await fetchReminders();
        const due = reminders.filter((reminder) => {
          const at = parseTimeToMinutes(reminder.reminder_time);
          return (
            at !== null &&
            Math.abs(minutes - at) <= 1 &&
            reminder.days_of_week.includes(dayKeyForDate(now)) &&
            isReminderActive(reminder, now)
          );
        });
        await Promise.all(due.map((reminder) => alertIfDue(reminder, serializeDateValue(now))));
      } catch (error) {
        // Quiet by design: a background check must not interrupt the user. It retries next minute.
        console.error("Reminder check failed:", error);
      }
    }

    check();
    const intervalId = window.setInterval(() => check(), CHECK_INTERVAL_MS);
    return () => window.clearInterval(intervalId);
  }, [userId, queryClient]);
}
