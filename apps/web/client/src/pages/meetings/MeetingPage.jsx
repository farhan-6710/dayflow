import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Link, useParams } from "react-router";

import MeetingCall from "@/components/meetings/MeetingCall";
import MeetingMessage from "@/components/meetings/MeetingMessage";
import CenteredLoading from "@/components/shared/CenteredLoading";
import { Button } from "@/components/ui/button";
import { buildClientProjectPath } from "@/constants/routes/clientPortalRoutes";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchActivityMeeting } from "@/services/client-activities/activitiesService";
import { linkPortalUser } from "@/services/client-portal/clientPortalService";
import { isActivityOpen } from "@/utils/client-activities/isActivityOpen";

// A video meeting: camera check, call, and the screen after it
export default function MeetingPage() {
  // Get the meeting id from the URL
  const { id: meetingId = "" } = useParams();

  // Why the call ended, null until then
  const [ended, setEnded] = useState(null);

  // Fetch the meeting using the activities API. A client may open this link before their first visit to the
  // portal, so connect them first
  const meetingQuery = useQuery({
    queryKey: QUERY_KEYS.ACTIVITY_MEETING(meetingId),
    queryFn: async () => {
      await linkPortalUser();
      return fetchActivityMeeting(meetingId);
    },
  });

  // While the meeting is loading, show the spinner
  if (meetingQuery.isPending) {
    return <CenteredLoading />;
  }

  // If the meeting could not be opened, say why
  if (meetingQuery.isLoadingError) {
    return (
      <MeetingMessage title="This meeting can't be opened" description={meetingQuery.error.message}>
        <Button size="lg" onClick={() => meetingQuery.refetch()}>
          Try again
        </Button>
        <Button asChild size="lg" variant="outline">
          <Link to="/">Go to the home page</Link>
        </Button>
      </MeetingMessage>
    );
  }

  const meeting = meetingQuery.data;
  const backPath =
    meeting.my_side === "workspace" ? buildProjectPath(meeting.project_id) : buildClientProjectPath(meeting.project_id);
  const backToProject = (
    <Button asChild size="lg" variant="outline">
      <Link to={backPath}>Back to the project</Link>
    </Button>
  );

  // A completed meeting has no call any more
  if (!isActivityOpen(meeting.status)) {
    return (
      <MeetingMessage title="This meeting is completed" description={meeting.title}>
        {backToProject}
      </MeetingMessage>
    );
  }

  // After the call, offer to join again
  if (ended) {
    return (
      <MeetingMessage title={ended} description={meeting.title}>
        {backToProject}
        <Button size="lg" onClick={() => setEnded(null)}>
          Rejoin
        </Button>
      </MeetingMessage>
    );
  }

  // Render the camera check, then the call
  return <MeetingCall meeting={meeting} backPath={backPath} onEnd={setEnded} />;
}
