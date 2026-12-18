import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ReminderFormFields from "@/components/reminders/ReminderFormFields";
import FormDialog from "@/components/shared/FormDialog";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { DEFAULT_TIME } from "@/constants/shared/times";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
import { createReminder, updateReminder } from "@/services/reminders/remindersService";
import type { Reminder, ReminderForm } from "@/types/reminders/reminder";
import { dayKeyForDate } from "@/utils/reminders/reminderSchedule";
import { showToast } from "@/utils/shared/showToast";

type ReminderFormDialogProps = {
  /** Null adds a new reminder */
  reminder: Reminder | null;
  onClose: () => void;
  onDelete: (reminder: Reminder) => void;
};

export default function ReminderFormDialog({ reminder, onClose, onDelete }: ReminderFormDialogProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // The form starts from the saved reminder. A new one repeats on today's weekday
  const savedForm: ReminderForm = {
    title: reminder?.title ?? "",
    description: reminder?.description ?? "",
    reminderTime: reminder?.reminder_time ?? DEFAULT_TIME,
    daysOfWeek: reminder?.days_of_week ?? [dayKeyForDate(new Date())],
    isDisabled: reminder?.is_disabled ?? false,
    disabledUntil: reminder?.disabled_until ?? "",
  };
  const [form, setForm] = useState(savedForm);

  // Update the reminder, or create a new one, then refresh the list and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        title: form.title.trim(),
        description: form.description.trim() || null,
        reminder_time: form.reminderTime,
        days_of_week: form.daysOfWeek,
        is_disabled: form.isDisabled,
        disabled_until: form.isDisabled ? form.disabledUntil || null : null,
      };
      return reminder ? updateReminder(reminder.id, input) : createReminder(user?.id ?? "", input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.REMINDERS });
      showToast("success", reminder ? "Reminder updated." : "Reminder added.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't save the reminder. Please try again."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!form.title.trim() || form.daysOfWeek.length === 0) {
      showToast("error", "Fill in the required fields.");
      throw new Error("A title and at least one day are required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "reminder-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !reminder,
    onSave: save,
    onClose,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    save().catch(() => undefined);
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
