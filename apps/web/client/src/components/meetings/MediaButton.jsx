import { Button } from "@/components/ui/button";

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
      className="size-12 rounded-full"
      aria-label={label}
      title={label}
      disabled={!hasDevice}
      onClick={onClick}
    >
      <Icon className="size-5" aria-hidden="true" />
    </Button>
  );
}
