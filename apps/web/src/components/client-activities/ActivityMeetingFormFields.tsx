import ActivityCommonFields from "@/components/client-activities/ActivityCommonFields";
import DatePicker from "@/components/shared/DatePicker";
import SelectField from "@/components/shared/SelectField";
import TimeSelect from "@/components/shared/TimeSelect";
import { ACTIVITY_VENUE_OPTIONS } from "@/constants/client-activities/activityOptions";
import type { ActivityMeetingForm } from "@/types/client-activities/activityForms";
import type { Project } from "@/types/projects/project";

type ActivityMeetingFormFieldsProps = {
  form: ActivityMeetingForm;
  onChange: (form: ActivityMeetingForm) => void;
  disabled: boolean;
  projects?: Project[];
  /** The end date is before the start date */
  endsTooEarly: boolean;
};

export default function ActivityMeetingFormFields({
  form,
  onChange,
  disabled,
  projects,
  endsTooEarly,
}: ActivityMeetingFormFieldsProps) {
  return (
    <>
      <ActivityCommonFields
        idPrefix="activity-meeting"
        form={form}
        onChange={(changes) => onChange({ ...form, ...changes })}
        disabled={disabled}
        projects={projects}
      />
      <SelectField
        label="Venue"
        value={form.venue}
        onChange={(venue) => onChange({ ...form, venue })}
        options={ACTIVITY_VENUE_OPTIONS}
        disabled={disabled}
      />
      <div className="grid gap-4 sm:grid-cols-2">
        <DatePicker
          id="activity-meeting-from"
          label="From date"
          value={form.fromDate}
          onChange={(fromDate) => onChange({ ...form, fromDate })}
          disabled={disabled}
        />
        <TimeSelect
          label="From time"
          value={form.fromTime}
          onChange={(fromTime) => onChange({ ...form, fromTime })}
          disabled={disabled}
        />
        <DatePicker
          id="activity-meeting-to"
          label="To date"
          value={form.toDate}
          onChange={(toDate) => onChange({ ...form, toDate })}
          disabled={disabled}
        />
        <TimeSelect
          label="To time"
          value={form.toTime}
          onChange={(toTime) => onChange({ ...form, toTime })}
          disabled={disabled}
        />
      </div>
      {endsTooEarly && (
        <p role="alert" className="text-sm">
          The end date can't be before the start date.
        </p>
      )}
    </>
  );
}
