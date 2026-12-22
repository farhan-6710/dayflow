import { Video } from "lucide-react";

import ActivityStatusBadge from "@/components/client-activities/ActivityStatusBadge";
import { Button } from "@/components/ui/button";

// The status of a row. An open meeting also gets the button to its Google Meet
export default function ActivityRowStatus({ row }) {
  return (
    <div className="flex shrink-0 items-center gap-2 @md:min-h-10">
      {row.meetLink && (
        <Button asChild variant="outline" className="h-10">
          <a href={row.meetLink} target="_blank" rel="noreferrer" aria-label={`Join "${row.title}" on Google Meet`}>
            <Video aria-hidden="true" />
            Join
          </a>
        </Button>
      )}
      <ActivityStatusBadge status={row.status} />
    </div>
  );
}
