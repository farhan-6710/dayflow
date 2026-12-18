import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

// Switches the microphone or the camera. Red while off. Solid, so it stays readable over any picture
// name: "microphone" or "camera", for screen readers
// hasDevice: false when there is nothing to switch
export default function MediaButton({ name, isOn, hasDevice, onIcon: OnIcon, offIcon: OffIcon, onClick }) {
  const Icon = isOn ? OnIcon : OffIcon;

  let label = isOn ? `Turn ${name} off` : `Turn ${name} on`;
  if (!hasDevice) {
    label = `No ${name}`;
  }

  return (
    <Button
      type="button"
      variant={isOn ? "outline" : "destructive"}
      className={cn("size-12 rounded-full", isOn ? "bg-card dark:bg-card" : "dark:bg-destructive")}
      aria-label={label}
      title={label}
      disabled={!hasDevice}
      onClick={onClick}
    >
      <Icon className="size-5" aria-hidden="true" />
    </Button>
  );
}
