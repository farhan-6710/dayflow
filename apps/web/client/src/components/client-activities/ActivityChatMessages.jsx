import { Fragment } from "react";
import { AnimatePresence } from "framer-motion";
import { format, isToday, isYesterday } from "date-fns";
import { Loader2 } from "lucide-react";

import ActivityChatMessage from "@/components/client-activities/ActivityChatMessage";

function dayLabel(date) {
  if (isToday(date)) return "Today";
  if (isYesterday(date)) return "Yesterday";
  return format(date, "MMM d, yyyy");
}

// The messages, with the day above the first one of each day
// messages: undefined while they load
export default function ActivityChatMessages({ messages, raisedBy, canEdit, onEdit, onDelete }) {
  const days = (messages ?? []).map((message) => dayLabel(new Date(message.created_at)));

  // Reversed, so the list starts at the newest message and stays there when one arrives
  return (
    <div
      role="log"
      aria-label="Messages"
      tabIndex={0}
      className="-mx-1 flex h-96 flex-col-reverse overflow-x-hidden overflow-y-auto rounded-lg px-1 outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
    >
      {!messages && (
        <div className="m-auto">
          <Loader2 className="size-5 animate-spin text-muted-foreground" aria-hidden="true" />
          <span className="sr-only">Loading the chat</span>
        </div>
      )}
      {messages?.length === 0 && (
        <p className="m-auto max-w-xs text-center text-sm text-muted-foreground text-pretty">
          No messages yet. What you write here goes straight to your {raisedBy === "client" ? "freelancer" : "client"}.
        </p>
      )}
      {messages && (
        <ul className="mb-auto flex flex-col gap-2 empty:hidden">
          <AnimatePresence initial={false}>
            {messages.map((message, index) => (
              <Fragment key={message.id}>
                {days[index] !== days[index - 1] && (
                  <li key={`day-${message.id}`} className="py-2 text-center text-xs text-muted-foreground">
                    {days[index]}
                  </li>
                )}
                <ActivityChatMessage
                  key={message.id}
                  message={message}
                  raisedBy={raisedBy}
                  canEdit={canEdit}
                  onEdit={() => onEdit(message)}
                  onDelete={() => onDelete(message)}
                />
              </Fragment>
            ))}
          </AnimatePresence>
        </ul>
      )}
    </div>
  );
}
