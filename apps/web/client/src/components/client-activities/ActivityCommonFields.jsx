import SelectField from "@/components/shared/SelectField";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import { ACTIVITY_STATUS_OPTIONS } from "@/constants/client-activities/activityOptions";

// The fields that tasks, meetings and calls all have
// onChange: gets only the field that changed
// projects: the projects to choose from. Left out on a project page
export default function ActivityCommonFields({ idPrefix, form, onChange, disabled, projects }) {
  return (
    <>
      {projects && (
        <SelectField
          label="Project"
          value={form.projectId}
          onChange={(projectId) => onChange({ projectId })}
          options={projects.map((project) => ({ value: project.id, label: project.name }))}
          placeholder={projects.length > 0 ? "Select a project" : "No projects yet"}
          disabled={disabled || projects.length === 0}
        />
      )}
      <TextField
        id={`${idPrefix}-title`}
        label="Title"
        value={form.title}
        onChange={(title) => onChange({ title })}
        disabled={disabled}
        required
      />
      <TextAreaField
        id={`${idPrefix}-description`}
        label="Description (optional)"
        value={form.description}
        onChange={(description) => onChange({ description })}
        disabled={disabled}
      />
      <SelectField
        label="Status"
        value={form.status}
        onChange={(status) => onChange({ status })}
        options={ACTIVITY_STATUS_OPTIONS}
        disabled={disabled}
      />
    </>
  );
}
