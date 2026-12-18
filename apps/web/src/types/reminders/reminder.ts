

export type ReminderDayKey = "mon" | "tue" | "wed" | "thu" | "fri" | "sat" | "sun";

export type Reminder = {
  id: string;
  user_id: string;
  title: string;
  description: string | null;
  reminder_time: string;
  days_of_week: ReminderDayKey[];
  is_disabled: boolean;
  disabled_until: string | null;
  created_at: string;
  updated_at: string;
};

/** What the reminder form holds while it is being filled in */
export type ReminderForm = {
  title: string;
  description: string;
  reminderTime: string;
  daysOfWeek: ReminderDayKey[];
  isDisabled: boolean;
  disabledUntil: string;
};
