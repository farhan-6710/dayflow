import { format } from "date-fns";

import { cn } from "@/lib/utils";

// Own messages sit on the right, the other person's on the left
export default function ActivityChatMessage({ message, isMine }) {
  return (
    <li className={cn("flex", isMine ? "justify-end" : "justify-start")}>
      <div
        className={cn(
          "max-w-[85%] min-w-0 rounded-xl px-3 py-2",
          isMine ? "bg-primary text-primary-foreground" : "border border-border bg-background",
        )}
      >
        <span className="sr-only">{isMine ? "You:" : "Them:"}</span>
        <p className="text-sm wrap-anywhere whitespace-pre-wrap">{message.body}</p>
        <p className={cn("mt-1 text-right text-xs", isMine ? "text-primary-foreground/80" : "text-muted-foreground")}>
          {format(new Date(message.created_at), "MMM d, h:mm a")}
        </p>
      </div>
    </li>
  );
}
