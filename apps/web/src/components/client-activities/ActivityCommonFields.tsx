import SelectField from "@/components/shared/SelectField";
import TextAreaField from "@/components/shared/TextAreaField";
import TextField from "@/components/shared/TextField";
import { ACTIVITY_STATUS_OPTIONS } from "@/constants/client-activities/activityOptions";
import type { ActivityCommonForm } from "@/types/client-activities/activityForms";
import type { Project } from "@/types/projects/project";

type ActivityCommonFieldsProps = {
  idPrefix: string;
  form: ActivityCommonForm;
  /** Gets only the field that changed */
  onChange: (changes: Partial<ActivityCommonForm>) => void;
  disabled: boolean;
  /** The projects to choose from. Left out on a project page */
  projects?: Project[];
};

// The fields that tasks, meetings and calls all have
export default function ActivityCommonFields({ idPrefix, form, onChange, disabled, projects }: ActivityCommonFieldsProps) {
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
