import OptionDropdown from "@/components/shared/OptionDropdown";
import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";

// A labelled dropdown for forms
export default function SelectField({
  label,
  value,
  onChange,
  options,
  placeholder,
  disabled,
}) {
  return (
    <div className={formFieldGroupClassName}>
      <span className={formLabelClassName}>{label}</span>
      <OptionDropdown
        label={label}
        value={value}
        onChange={onChange}
        options={options}
        placeholder={placeholder}
        disabled={disabled}
        className="bg-background"
      />
    </div>
  );
}
