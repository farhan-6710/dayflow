import ReminderDaysPicker from "@/components/reminders/ReminderDaysPicker";
import DatePicker from "@/components/shared/DatePicker";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import TimeSelect from "@/components/shared/TimeSelect";
import { Switch } from "@/components/ui/switch";
import type { ReminderForm } from "@/types/reminders/reminder";

type ReminderFormFieldsProps = {
  form: ReminderForm;
  onChange: (form: ReminderForm) => void;
  disabled: boolean;
};

export default function ReminderFormFields({ form, onChange, disabled }: ReminderFormFieldsProps) {
  return (
    <>
      <TextField
        id="reminder-title"
        label="Title"
        value={form.title}
        onChange={(title) => onChange({ ...form, title })}
        disabled={disabled}
        required
      />
      <TextAreaField
        id="reminder-description"
        label="Description (optional)"
        value={form.description}
        onChange={(description) => onChange({ ...form, description })}
        disabled={disabled}
      />
      <TimeSelect
        label="Time"
        value={form.reminderTime}
        onChange={(reminderTime) => onChange({ ...form, reminderTime })}
        disabled={disabled}
      />
      <ReminderDaysPicker
        value={form.daysOfWeek}
        onChange={(daysOfWeek) => onChange({ ...form, daysOfWeek })}
        disabled={disabled}
      />
      <div className="flex min-h-10 items-center justify-between gap-4">
        <label htmlFor="reminder-disabled" className="text-sm">
          Turn off for now
        </label>
        <Switch
          id="reminder-disabled"
          className="relative after:absolute after:-inset-3"
          checked={form.isDisabled}
          disabled={disabled}
          onCheckedChange={(isDisabled) => onChange({ ...form, isDisabled })}
        />
      </div>
      {form.isDisabled && (
        <DatePicker
          id="reminder-disabled-until"
          label="Off until (optional)"
          placeholder="Until you turn it back on"
          value={form.disabledUntil}
          onChange={(disabledUntil) => onChange({ ...form, disabledUntil })}
          onClear={() => onChange({ ...form, disabledUntil: "" })}
          disabled={disabled}
        />
      )}
    </>
  );
}
