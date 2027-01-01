import { useEffect, useRef, useState } from "react";
import { NotebookPen } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import ClientPrivateNoteForm from "@/components/clients/ClientPrivateNoteForm";
import ClientPrivateNoteRow from "@/components/clients/ClientPrivateNoteRow";
import DeletePrivateNoteDialog from "@/components/clients/DeletePrivateNoteDialog";
import PanelHeading from "@/components/shared/PanelHeading";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The freelancer's private notes about a client. The client never sees them
export default function ClientPrivateNotes({ client, notes }) {
  const listRef = useRef(null);

  // The note being edited or deleted, null when there is none
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Show the newest note. Scrolls this list only, so the page never moves
  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [notes.length]);

  return (
    <FadeIn as="section" className={cn(panelClassName, "flex min-w-0 flex-col p-5")}>
      <PanelHeading icon={NotebookPen} title="Private notes" />
      {notes.length > 0 ? (
        <ul ref={listRef} className="mt-3 flex max-h-96 flex-col gap-2 overflow-y-auto pr-1">
          {notes.map((note) => (
            <ClientPrivateNoteRow
              key={note.id}
              note={note}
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
      {/* The key starts the form again with the text of the note being edited */}
      <ClientPrivateNoteForm
        key={editing?.id ?? "new"}
        clientId={client.id}
        editing={editing}
        onDone={() => setEditing(null)}
      />
      <AnimatePresence>
        {deleting && (
          <DeletePrivateNoteDialog
            key={deleting.id}
            note={deleting}
            onClose={() => setDeleting(null)}
            onDeleted={() => {
              if (editing?.id === deleting.id) setEditing(null);
            }}
          />
        )}
      </AnimatePresence>
    </FadeIn>
  );
}
