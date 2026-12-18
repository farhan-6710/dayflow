import CopyMeetingLink from "@/components/meetings/CopyMeetingLink";
import MediaButtons from "@/components/meetings/MediaButtons";
import MeetingVideo from "@/components/meetings/MeetingVideo";
import BackLink from "@/components/shared/BackLink";
import { Button } from "@/components/ui/button";
import { formatActivityDateTime } from "@/utils/client-activities/formatActivityDateTime";

// Before the call: check the camera and microphone, then join
// stream: null while the camera opens
// error: why the last try to join failed, or null
export default function MeetingLobby({ meeting, backPath, stream, problem, media, onToggle, error, onJoin }) {
  return (
    <main className="mx-auto flex min-h-svh w-full max-w-xl flex-col justify-center gap-5 px-4 py-8">
      <header>
        <BackLink to={backPath}>{meeting.project_name}</BackLink>
        <h1 className="mt-1 text-3xl leading-tight wrap-anywhere">{meeting.title}</h1>
        <p className="mt-2 text-muted-foreground">{formatActivityDateTime(meeting.from_date, meeting.from_time)}</p>
      </header>
      <MeetingVideo
        stream={stream}
        name={meeting.my_name}
        media={media}
        isMe
        className="aspect-video rounded-xl border border-border"
      />
      <div className="flex justify-center gap-3">
        <MediaButtons stream={stream} media={media} onToggle={onToggle} />
      </div>
      {problem && (
        <p role="status" className="text-center text-sm text-muted-foreground text-pretty">
          {problem}
        </p>
      )}
      {error && (
        <p role="alert" className="text-center text-sm text-pretty">
          {error}
        </p>
      )}
      <div className="flex flex-wrap justify-center gap-2">
        <CopyMeetingLink meetingId={meeting.id} />
        <Button size="lg" disabled={!stream} onClick={onJoin}>
          {stream ? "Join now" : "Starting camera…"}
        </Button>
      </div>
    </main>
  );
}
