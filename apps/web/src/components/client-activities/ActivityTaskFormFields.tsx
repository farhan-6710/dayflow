import ActivityCommonFields from "@/components/client-activities/ActivityCommonFields";
import DatePicker from "@/components/shared/DatePicker";
import SelectField from "@/components/shared/SelectField";
import TimeSelect from "@/components/shared/TimeSelect";
import { ACTIVITY_PRIORITY_OPTIONS } from "@/constants/client-activities/activityOptions";
import type { ActivityTaskForm } from "@/types/client-activities/activityForms";
import type { Project } from "@/types/projects/project";

type ActivityTaskFormFieldsProps = {
  form: ActivityTaskForm;
  onChange: (form: ActivityTaskForm) => void;
  disabled: boolean;
  projects?: Project[];
};

export default function ActivityTaskFormFields({ form, onChange, disabled, projects }: ActivityTaskFormFieldsProps) {
  return (
    <>
      <ActivityCommonFields
        idPrefix="activity-task"
        form={form}
        onChange={(changes) => onChange({ ...form, ...changes })}
        disabled={disabled}
        projects={projects}
      />
      <SelectField
        label="Priority"
        value={form.priority}
        onChange={(priority) => onChange({ ...form, priority })}
        options={ACTIVITY_PRIORITY_OPTIONS}
        disabled={disabled}
      />
      <div className="grid gap-4 sm:grid-cols-2">
        <DatePicker
          id="activity-task-date"
          label="Due date"
          value={form.etaDate}
          onChange={(etaDate) => onChange({ ...form, etaDate })}
          disabled={disabled}
        />
        <TimeSelect
          label="Due time"
          value={form.etaTime}
          onChange={(etaTime) => onChange({ ...form, etaTime })}
          disabled={disabled}
        />
      </div>
    </>
  );
}
