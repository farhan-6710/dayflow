import { ScreenShare, ScreenShareOff } from "lucide-react";

import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

// Starts or stops sharing the screen. Phones can't share theirs, so there it is hidden
export default function ScreenShareButton({ isSharing, onStart, onStop }) {
  if (!navigator.mediaDevices?.getDisplayMedia) return null;

  const Icon = isSharing ? ScreenShareOff : ScreenShare;
  const label = isSharing ? "Stop sharing your screen" : "Share your screen";

  return (
    <Button
      type="button"
      variant={isSharing ? "default" : "outline"}
      className={cn("size-12 rounded-full", !isSharing && "bg-card dark:bg-card")}
      aria-label={label}
      title={label}
      onClick={isSharing ? onStop : onStart}
    >
      <Icon className="size-5" aria-hidden="true" />
    </Button>
  );
}
