import { useEffect, useRef, useState } from "react";
import { MessageSquare } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import ClientChatComposer from "@/components/clients/ClientChatComposer";
import ClientChatMessageRow from "@/components/clients/ClientChatMessageRow";
import DeleteChatMessageDialog from "@/components/clients/DeleteChatMessageDialog";
import PanelHeading from "@/components/shared/PanelHeading";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import type { Client } from "@/types/clients/client";
import type { ClientChatMessage } from "@/types/clients/clientChatMessage";

type ClientChatProps = {
  client: Client;
  messages: ClientChatMessage[];
};

export default function ClientChat({ client, messages }: ClientChatProps) {
  const { user } = useAuth();
  const listRef = useRef<HTMLUListElement>(null);

  // The message being edited or deleted, null when there is none
  const [editing, setEditing] = useState<ClientChatMessage | null>(null);
  const [deleting, setDeleting] = useState<ClientChatMessage | null>(null);

  // Show the newest message. Scrolls this list only, so the page never moves
  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [messages.length]);

  return (
    <Reveal as="section" className={cn(panelClassName, "flex min-w-0 flex-col p-5")}>
      <PanelHeading icon={MessageSquare} title="Conversation" />
      {messages.length > 0 ? (
        <ul ref={listRef} className="mt-3 flex max-h-96 flex-col gap-2 overflow-y-auto pr-1">
          {messages.map((message) => (
            <ClientChatMessageRow
              key={message.id}
              message={message}
              clientLabel={client.company_name}
              isOwn={message.author_user_id === user?.id}
              onEdit={setEditing}
              onDelete={setDeleting}
            />
          ))}
        </ul>
      ) : (
        <p className="py-8 text-center text-sm text-muted-foreground">
          No messages yet. Keep notes and updates about {client.company_name} here.
        </p>
      )}
      {/* The key starts the composer again with the text of the message being edited */}
      <ClientChatComposer
        key={editing?.id ?? "new"}
        clientId={client.id}
        editing={editing}
        onDone={() => setEditing(null)}
      />
      <AnimatePresence>
        {deleting && (
          <DeleteChatMessageDialog
            key={deleting.id}
            message={deleting}
            onClose={() => setDeleting(null)}
            onDeleted={() => {
              if (editing?.id === deleting.id) setEditing(null);
            }}
          />
        )}
      </AnimatePresence>
    </Reveal>
  );
}
