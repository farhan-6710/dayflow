import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { Textarea } from "@/components/ui/textarea";

// A labelled multi-line input for forms
export default function TextAreaField({ id, label, onChange, ...props }) {
  return (
    <div className={formFieldGroupClassName}>
      <label htmlFor={id} className={formLabelClassName}>
        {label}
      </label>
      <Textarea id={id} className="min-h-20 bg-background" onChange={(event) => onChange(event.target.value)} {...props} />
    </div>
  );
}
