import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { cn } from "@/lib/utils";
import type { ReminderDayKey } from "@/types/reminders/reminder";
import { REMINDER_DAYS } from "@/utils/reminders/reminderSchedule";

type ReminderDaysPickerProps = {
  value: ReminderDayKey[];
  onChange: (days: ReminderDayKey[]) => void;
  disabled: boolean;
};

/** Mon–Sun toggle buttons for the days a reminder repeats on. */
export default function ReminderDaysPicker({ value, onChange, disabled }: ReminderDaysPickerProps) {
  return (
    <div className={formFieldGroupClassName}>
      <span className={formLabelClassName}>Repeat on</span>
      <div className="flex flex-wrap gap-1" role="group" aria-label="Repeat on">
        {REMINDER_DAYS.map((day) => {
          const selected = value.includes(day.key);
          return (
            <button
              key={day.key}
              type="button"
              aria-pressed={selected}
              disabled={disabled}
              onClick={() => onChange(selected ? value.filter((key) => key !== day.key) : [...value, day.key])}
              className={cn(
                "h-10 min-w-11 rounded-lg border border-border px-2 text-sm transition-colors outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50",
                selected ? "bg-primary text-primary-foreground" : "bg-background hover:bg-accent",
              )}
            >
              {day.label}
            </button>
          );
        })}
      </div>
    </div>
  );
}
