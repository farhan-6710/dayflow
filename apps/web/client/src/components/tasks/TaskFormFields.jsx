import DatePicker from "@/components/shared/DatePicker";
import SelectField from "@/components/shared/SelectField";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import TimeSelect from "@/components/shared/TimeSelect";
import TaskProjectField from "@/components/tasks/TaskProjectField";
import { TASK_PRIORITY_OPTIONS, TASK_STATUS_OPTIONS } from "@/constants/tasks/taskStatus";

// The inputs of the task form. TaskFormDialog saves them
export default function TaskFormFields({ form, onChange, disabled }) {
  return (
    <>
      <TextField
        id="task-title"
        label="Title"
        value={form.title}
        onChange={(title) => onChange({ ...form, title })}
        disabled={disabled}
        required
      />
      <TextAreaField
        id="task-description"
        label="Description (optional)"
        value={form.description}
        onChange={(description) => onChange({ ...form, description })}
        disabled={disabled}
      />
      <TaskProjectField
        value={form.projectId}
        onChange={(projectId) => onChange({ ...form, projectId })}
        disabled={disabled}
      />
      <div className="grid gap-4 sm:grid-cols-2">
        <SelectField
          label="Priority"
          value={form.priority}
          onChange={(priority) => onChange({ ...form, priority })}
          options={TASK_PRIORITY_OPTIONS}
          disabled={disabled}
        />
        <SelectField
          label="Status"
          value={form.status}
          onChange={(status) => onChange({ ...form, status })}
          options={TASK_STATUS_OPTIONS}
          disabled={disabled}
        />
        <DatePicker
          id="task-due-date"
          label="Due date"
          value={form.dueDate}
          onChange={(dueDate) => onChange({ ...form, dueDate })}
          onClear={() => onChange({ ...form, dueDate: "" })}
          disabled={disabled}
        />
        <TimeSelect
          label="Due time"
          value={form.dueTime}
          onChange={(dueTime) => onChange({ ...form, dueTime })}
          disabled={disabled || !form.dueDate}
        />
      </div>
    </>
  );
}
