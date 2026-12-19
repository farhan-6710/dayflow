import OptionDropdown from "@/components/shared/OptionDropdown";
import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { AVAILABLE_TIMES } from "@/constants/shared/times";

// A labelled dropdown of times for forms
export default function TimeSelect({ label, value, onChange, disabled = false }) {
  // Older rows may hold a time outside the half-hour list: keep it selectable.
  const times = value && !AVAILABLE_TIMES.includes(value) ? [value, ...AVAILABLE_TIMES] : AVAILABLE_TIMES;

  return (
    <div className={formFieldGroupClassName}>
      <span className={formLabelClassName}>{label}</span>
      <OptionDropdown
        label={label}
        value={value}
        onChange={onChange}
        options={times.map((time) => ({ value: time, label: time }))}
        placeholder="Select time"
        disabled={disabled}
        className="bg-background"
      />
    </div>
  );
}
