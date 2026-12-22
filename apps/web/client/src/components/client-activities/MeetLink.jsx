import { Video } from "lucide-react";

// An online meeting's Google Meet link, which opens in a new tab
export default function MeetLink({ link }) {
  return (
    <p className="flex min-w-0 items-center gap-2 text-sm">
      <Video className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
      <a href={link} target="_blank" rel="noreferrer" className="truncate text-brand-text underline underline-offset-4">
        {link}
      </a>
    </p>
  );
}
