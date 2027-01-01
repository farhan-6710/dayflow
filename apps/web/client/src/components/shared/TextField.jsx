import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { Input } from "@/components/ui/input";

// A labelled input for forms
export default function TextField({ id, label, hint, onChange, ...inputProps }) {
  return (
    <div className={formFieldGroupClassName}>
      <label htmlFor={id} className={formLabelClassName}>
        {label}
      </label>
      <Input
        id={id}
        className="h-10 bg-background disabled:bg-muted"
        aria-describedby={hint ? `${id}-hint` : undefined}
        onChange={(event) => onChange?.(event.target.value)}
        {...inputProps}
      />
      {hint && (
        <p id={`${id}-hint`} className="text-xs wrap-anywhere text-muted-foreground">
          {hint}
        </p>
      )}
    </div>
  );
}
