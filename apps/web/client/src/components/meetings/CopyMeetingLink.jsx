import { Link2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import { BRAND_SITE_URL } from "@/constants/brand/brandManifest";
import { buildMeetingPath } from "@/constants/routes/meetingRoutes";
import { isDesktopApp } from "@/utils/shared/platform";
import { showToast } from "@/utils/shared/showToast";

// Copies the meeting's link, to send to the other person
export default function CopyMeetingLink({ meetingId }) {
  const copy = async () => {
    // The desktop app has no web address of its own
    const origin = isDesktopApp() ? (import.meta.env.VITE_APP_ORIGIN ?? BRAND_SITE_URL) : window.location.origin;
    try {
      await navigator.clipboard.writeText(new URL(buildMeetingPath(meetingId), origin).href);
      showToast("success", "Link copied.");
    } catch {
      showToast("error", "Couldn't copy the link. Copy it from the address bar.");
    }
  };

  return (
    <Button type="button" variant="outline" size="lg" onClick={copy}>
      <Link2 aria-hidden="true" />
      Copy link
    </Button>
  );
}
