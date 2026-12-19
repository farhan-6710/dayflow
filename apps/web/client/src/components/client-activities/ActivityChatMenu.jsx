import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Copy, MoreVertical, Pencil, Trash2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { CHAT_REACTIONS } from "@/constants/client-activities/activityOptions";
import { cn } from "@/lib/utils";
import { reactToActivityMessage } from "@/services/client-activities/activityMessagesService";
import { showMessage } from "@/utils/client-activities/chatCache";
import { showToast } from "@/utils/shared/showToast";

// The three dots of a message: react to it, copy it, and change or delete an own one
export default function ActivityChatMenu({ message, isMine, raisedBy, onEdit, onDelete }) {
  const queryClient = useQueryClient();
  const myReaction = raisedBy === "client" ? message.client_reaction : message.workspace_reaction;

  // Save the reaction. Choosing the same one again takes it back
  const reactMutation = useMutation({
    mutationFn: (reaction) =>
      reactToActivityMessage(message.id, { raised_by: raisedBy, reaction: reaction === myReaction ? null : reaction }),
    onSuccess: (saved) => showMessage(queryClient, saved),
    onError: (error) => showToast("error", error.message),
  });

  const copyText = async () => {
    try {
      await navigator.clipboard.writeText(message.body);
      showToast("success", "Message copied.");
    } catch {
      showToast("error", "Couldn't copy the message.");
    }
  };

  return (
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        <Button
          variant="ghost"
          size="icon-sm"
          aria-label="Message actions"
          disabled={reactMutation.isPending}
          className="relative text-muted-foreground after:absolute after:-inset-1"
        >
          <MoreVertical aria-hidden="true" />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align={isMine ? "end" : "start"}>
        <div className="flex gap-1">
          {CHAT_REACTIONS.map(({ emoji, label }) => (
            <DropdownMenuItem
              key={emoji}
              aria-label={emoji === myReaction ? `Remove ${label}` : `React with ${label}`}
              onSelect={() => reactMutation.mutate(emoji)}
              className={cn("size-10 justify-center p-0 text-lg", emoji === myReaction && "bg-accent")}
            >
              {emoji}
            </DropdownMenuItem>
          ))}
        </div>
        <DropdownMenuSeparator />
        <DropdownMenuItem onSelect={copyText}>
          <Copy aria-hidden="true" />
          Copy
        </DropdownMenuItem>
        {isMine && (
          <>
            <DropdownMenuItem onSelect={onEdit}>
              <Pencil aria-hidden="true" />
              Edit
            </DropdownMenuItem>
            <DropdownMenuItem onSelect={onDelete}>
              <Trash2 className="text-destructive" aria-hidden="true" />
              Delete
            </DropdownMenuItem>
          </>
        )}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
