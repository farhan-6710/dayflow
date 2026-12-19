import { useEffect, useRef, useState } from "react";
import { NotebookPen } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import ClientChatComposer from "@/components/clients/ClientChatComposer";
import ClientChatMessageRow from "@/components/clients/ClientChatMessageRow";
import DeleteChatMessageDialog from "@/components/clients/DeleteChatMessageDialog";
import { CardArt } from "@/components/shared/Art";
import PanelHeading from "@/components/shared/PanelHeading";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The freelancer's private notes about a client. The client never sees them
export default function ClientChat({ client, messages }) {
  const listRef = useRef(null);

  // The message being edited or deleted, null when there is none
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Show the newest message. Scrolls this list only, so the page never moves
  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [messages.length]);

  return (
    <Reveal as="section" className={cn(panelClassName, "flex min-w-0 flex-col p-5")}>
      <CardArt name="notes" />
      <PanelHeading icon={NotebookPen} title="Private notes" />
      {messages.length > 0 ? (
        <ul ref={listRef} className="mt-3 flex max-h-96 flex-col gap-2 overflow-y-auto pr-1">
          {messages.map((message) => (
            <ClientChatMessageRow
              key={message.id}
              message={message}
              onEdit={setEditing}
              onDelete={setDeleting}
            />
          ))}
        </ul>
      ) : (
        <p className="py-8 text-center text-sm text-muted-foreground">
          No notes yet. Keep updates about {client.company_name} here. Only you can see them.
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
