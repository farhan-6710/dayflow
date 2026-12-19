import { Switch } from "@/components/ui/switch";

// A label, its description and a switch
export default function PreferenceToggleRow({
  id,
  title,
  description,
  checked,
  disabled,
  onCheckedChange,
}) {
  return (
    <div className="flex items-start justify-between gap-4 py-3 first:pt-0 last:pb-0">
      <div className="min-w-0">
        <label htmlFor={id} className="text-sm font-medium">
          {title}
        </label>
        <p className="mt-0.5 text-sm text-muted-foreground text-pretty">{description}</p>
      </div>
      <Switch
        id={id}
        className="relative mt-0.5 shrink-0 after:absolute after:-inset-3"
        checked={checked}
        disabled={disabled}
        onCheckedChange={onCheckedChange}
      />
    </div>
  );
}
