import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { Input } from "@/components/ui/input";
import type { ComponentProps } from "react";

type TextFieldProps = Omit<ComponentProps<"input">, "onChange" | "id"> & {
  id: string;
  label: string;
  hint?: string;
  onChange?: (value: string) => void;
};

export default function TextField({ id, label, hint, onChange, ...inputProps }: TextFieldProps) {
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
        <p id={`${id}-hint`} className="text-xs text-muted-foreground">
          {hint}
        </p>
      )}
    </div>
  );
}
