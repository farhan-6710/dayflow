import OptionDropdown from "@/components/shared/OptionDropdown";
import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";

type SelectFieldProps<T extends string> = {
  label: string;
  value: T;
  onChange: (value: T) => void;
  options: { value: T; label: string }[];
  placeholder?: string;
  disabled?: boolean;
};

// A labelled dropdown for forms
export default function SelectField<T extends string>({
  label,
  value,
  onChange,
  options,
  placeholder,
  disabled,
}: SelectFieldProps<T>) {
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
