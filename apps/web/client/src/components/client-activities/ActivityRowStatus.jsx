import { Video } from "lucide-react";
import { Link } from "react-router";

import ActivityStatusBadge from "@/components/client-activities/ActivityStatusBadge";
import { Button } from "@/components/ui/button";

// The status of a row. An open meeting also gets the button to its video call
export default function ActivityRowStatus({ row }) {
  return (
    <div className="flex shrink-0 items-center gap-2 @md:min-h-10">
      {row.joinPath && (
        <Button asChild variant="outline" className="h-10">
          <Link to={row.joinPath} aria-label={`Join "${row.title}"`}>
            <Video aria-hidden="true" />
            Join
          </Link>
        </Button>
      )}
      <ActivityStatusBadge status={row.status} />
    </div>
  );
}
