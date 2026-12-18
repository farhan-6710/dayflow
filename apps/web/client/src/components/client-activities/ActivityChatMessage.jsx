import { AnimatePresence, m } from "framer-motion";
import { format } from "date-fns";

import ActivityChatMenu from "@/components/client-activities/ActivityChatMenu";
import { cn } from "@/lib/utils";

// One message: own ones on the right, the other person's on the left, with the reactions on its lower edge.
// It grows in when it is sent and folds away when it is deleted
export default function ActivityChatMessage({ message, raisedBy, canEdit, onEdit, onDelete }) {
  const isMine = message.raised_by === raisedBy;
  const reactions = [message.workspace_reaction, message.client_reaction].filter(Boolean);

  return (
    <m.li
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, height: 0 }}
      transition={{ duration: 0.2, ease: "easeOut" }}
      className={cn("flex items-center gap-1", isMine && "flex-row-reverse")}
    >
      <div className={cn("relative max-w-[80%] min-w-0", reactions.length > 0 && "pb-3")}>
        <div
          className={cn(
            "rounded-xl px-3.5 py-2",
            isMine ? "rounded-br-sm bg-primary text-primary-foreground" : "rounded-bl-sm border border-border bg-background",
          )}
        >
          <span className="sr-only">{isMine ? "You:" : "Them:"}</span>
          <p className="text-sm wrap-anywhere whitespace-pre-wrap">{message.body}</p>
          <p className={cn("mt-0.5 text-right text-xs", isMine ? "text-primary-foreground/80" : "text-muted-foreground")}>
            {message.edited_at && "Edited · "}
            {format(new Date(message.created_at), "h:mm a")}
          </p>
        </div>
        <AnimatePresence initial={false}>
          {reactions.length > 0 && (
            <m.span
              initial={{ opacity: 0, scale: 0.5 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.5 }}
              transition={{ duration: 0.15 }}
              aria-label={`Reactions: ${reactions.join(" ")}`}
              role="img"
              className={cn(
                "absolute bottom-0 rounded-full border border-border bg-card px-1.5 text-sm leading-6 shadow-sm",
                isMine ? "right-3" : "left-3",
              )}
            >
              {reactions.join(" ")}
            </m.span>
          )}
        </AnimatePresence>
      </div>
      {canEdit && (
        <ActivityChatMenu message={message} isMine={isMine} raisedBy={raisedBy} onEdit={onEdit} onDelete={onDelete} />
      )}
    </m.li>
  );
}
