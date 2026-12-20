import { AVATAR_COLORS, avatarStyle } from "@/constants/shared/avatarColors";
import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { cn } from "@/lib/utils";

// The colour dots in the project and client forms
export default function ColorPicker({ value, onChange }) {
  return (
    <div className={formFieldGroupClassName}>
      <span className={formLabelClassName}>Colour</span>
      <div className="flex flex-wrap gap-0.5">
        {AVATAR_COLORS.map(({ name, hex }) => (
          <button
            key={hex}
            type="button"
            title={name}
            aria-label={name}
            aria-pressed={hex === value}
            onClick={() => onChange(hex)}
            className="flex size-9 items-center justify-center rounded-full outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
          >
            <span
              style={avatarStyle(hex)}
              className={cn(
                "size-7 rounded-full transition-colors",
                hex === value && "outline-2 outline-offset-2 outline-foreground",
              )}
            />
          </button>
        ))}
      </div>
    </div>
  );
}
