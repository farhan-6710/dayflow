import { PROJECT_COLOR_PRESETS, resolveProjectColor } from "@/constants/projects/projectColors";
import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { cn } from "@/lib/utils";

type ProjectColorPickerProps = {
  value: string;
  onChange: (color: string) => void;
};

export default function ProjectColorPicker({ value, onChange }: ProjectColorPickerProps) {
  return (
    <div className={formFieldGroupClassName}>
      <span className={formLabelClassName}>Colour</span>
      <div className="flex flex-wrap gap-1">
        {PROJECT_COLOR_PRESETS.map((color) => (
          <button
            key={color}
            type="button"
            aria-label={`Use colour ${color}`}
            aria-pressed={color === value}
            onClick={() => onChange(color)}
            className="flex size-10 items-center justify-center rounded-full outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
          >
            <span
              style={{ backgroundColor: resolveProjectColor(color) }}
              className={cn(
                "size-7 rounded-full transition-colors",
                color === value && "outline-2 outline-offset-2 outline-foreground",
              )}
            />
          </button>
        ))}
      </div>
    </div>
  );
}
