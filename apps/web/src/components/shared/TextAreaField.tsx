import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { Textarea } from "@/components/ui/textarea";
import type { ComponentProps } from "react";

type TextAreaFieldProps = Omit<ComponentProps<"textarea">, "onChange" | "id"> & {
  id: string;
  label: string;
  onChange: (value: string) => void;
};

export default function TextAreaField({ id, label, onChange, ...props }: TextAreaFieldProps) {
  return (
    <div className={formFieldGroupClassName}>
      <label htmlFor={id} className={formLabelClassName}>
        {label}
      </label>
      <Textarea id={id} className="min-h-20 bg-background" onChange={(event) => onChange(event.target.value)} {...props} />
    </div>
  );
}
