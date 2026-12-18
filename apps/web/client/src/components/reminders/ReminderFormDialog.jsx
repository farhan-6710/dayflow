import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ReminderFormFields from "@/components/reminders/ReminderFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { DEFAULT_TIME } from "@/constants/shared/times";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createReminder, updateReminder } from "@/services/reminders/remindersService";
import { dayKeyForDate } from "@/utils/reminders/reminderSchedule";
import { showToast } from "@/utils/shared/showToast";

// reminder: null adds a new reminder
export default function ReminderFormDialog({ reminder, onClose, onDelete }) {
  const queryClient = useQueryClient();

  // The form starts from the saved reminder. A new one repeats on today's weekday
  const savedForm = {
    title: reminder?.title ?? "",
    description: reminder?.description ?? "",
    reminderTime: reminder?.reminder_time ?? DEFAULT_TIME,
    daysOfWeek: reminder?.days_of_week ?? [dayKeyForDate(new Date())],
    isDisabled: reminder?.is_disabled ?? false,
    disabledUntil: reminder?.disabled_until ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the reminder, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.title.trim() || form.daysOfWeek.length === 0) {
        throw new Error("Fill in the required fields.");
      }

      const payload = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        reminder_time: form.reminderTime,
        days_of_week: form.daysOfWeek,
        is_disabled: form.isDisabled,
        disabled_until: form.isDisabled ? form.disabledUntil || null : null,
      };
      return reminder ? updateReminder(reminder.id, payload) : createReminder(payload);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.REMINDERS });
      showToast("success", reminder ? "Reminder updated." : "Reminder added.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useUnsavedDialog({
    id: "reminder-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !reminder,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <FormDialog
      title={reminder ? "Edit reminder" : "New reminder"}
      description="A nudge that repeats on the days you choose."
      submitLabel={reminder ? "Save reminder" : "Add reminder"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={reminder ? () => onDelete(reminder) : undefined}
    >
      <ReminderFormFields form={form} onChange={setForm} disabled={saveMutation.isPending} />
    </FormDialog>
  );
}
