import ActivityCommonFields from "@/components/client-activities/ActivityCommonFields";
import DatePicker from "@/components/shared/DatePicker";
import TextField from "@/components/shared/TextField";
import TimeSelect from "@/components/shared/TimeSelect";
import type { ActivityCallForm } from "@/types/client-activities/activityForms";
import type { Project } from "@/types/projects/project";

type ActivityCallFormFieldsProps = {
  form: ActivityCallForm;
  onChange: (form: ActivityCallForm) => void;
  disabled: boolean;
  projects?: Project[];
};

export default function ActivityCallFormFields({ form, onChange, disabled, projects }: ActivityCallFormFieldsProps) {
  return (
    <>
      <ActivityCommonFields
        idPrefix="activity-call"
        form={form}
        onChange={(changes) => onChange({ ...form, ...changes })}
        disabled={disabled}
        projects={projects}
      />
      <div className="grid gap-4 sm:grid-cols-2">
        <DatePicker
          id="activity-call-date"
          label="Date"
          value={form.startDate}
          onChange={(startDate) => onChange({ ...form, startDate })}
          disabled={disabled}
        />
        <TimeSelect
          label="Start time"
          value={form.startTime}
          onChange={(startTime) => onChange({ ...form, startTime })}
          disabled={disabled}
        />
      </div>
      <TextField
        id="activity-call-duration"
        label="Duration (minutes)"
        type="number"
        min={1}
        value={form.durationMinutes}
        onChange={(durationMinutes) => onChange({ ...form, durationMinutes })}
        disabled={disabled}
        required
      />
    </>
  );
}
