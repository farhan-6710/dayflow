import { format } from "date-fns";
import { Pencil, Trash2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";

type ClientChatMessageRowProps = {
  message: ClientChatMessage;
  onEdit: (message: ClientChatMessage) => void;
  onDelete: (message: ClientChatMessage) => void;
};

// Every message is from the signed-in freelancer
export default function ClientChatMessageRow({ message, onEdit, onDelete }: ClientChatMessageRowProps) {
  const { displayName } = useUserDisplay();

  return (
    <li className="flex justify-end">
      <div className="max-w-[85%] min-w-0 rounded-xl bg-primary px-3 py-2 text-primary-foreground">
        <p className="text-xs text-primary-foreground/80">
          {displayName} · {format(new Date(message.created_at), "MMM d, h:mm a")}
          {message.updated_at !== message.created_at && " · edited"}
        </p>
        <p className="mt-0.5 text-sm break-words whitespace-pre-wrap">{message.body}</p>
        <div className="mt-1 flex justify-end">
          <Button
            variant="ghost"
            size="icon-sm"
            className="size-8 text-primary-foreground/80 hover:bg-primary-foreground/15 hover:text-primary-foreground"
            aria-label="Edit message"
            onClick={() => onEdit(message)}
          >
            <Pencil aria-hidden="true" />
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            className="size-8 text-primary-foreground/80 hover:bg-primary-foreground/15 hover:text-primary-foreground"
            aria-label="Delete message"
            onClick={() => onDelete(message)}
          >
            <Trash2 aria-hidden="true" />
          </Button>
        </div>
      </div>
    </li>
  );
}
