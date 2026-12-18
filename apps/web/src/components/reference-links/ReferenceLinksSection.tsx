import { useState } from "react";
import type { QueryKey } from "@tanstack/react-query";
import { Link2, Plus } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import DeleteReferenceLinkDialog from "@/components/reference-links/DeleteReferenceLinkDialog";
import ReferenceLinkFormDialog from "@/components/reference-links/ReferenceLinkFormDialog";
import ReferenceLinkRow from "@/components/reference-links/ReferenceLinkRow";
import EmptyState from "@/components/shared/EmptyState";
import PanelHeading from "@/components/shared/PanelHeading";
import Reveal from "@/components/shared/Reveal";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { ReferenceLink, ReferenceLinkInput } from "@/types/reference-links/referenceLink";

type ReferenceLinksSectionProps = {
  links: ReferenceLink[];
  canEdit: boolean;
  /** "project" or "note", used in the text */
  ownerLabel: string;
  /** Projects and notes keep their links in separate tables, so each page passes its own key and functions */
  queryKey: QueryKey;
  createLink: (input: ReferenceLinkInput) => Promise<ReferenceLink>;
  updateLink: (linkId: string, input: ReferenceLinkInput) => Promise<ReferenceLink>;
  deleteLink: (linkId: string) => Promise<void>;
};

export default function ReferenceLinksSection({
  links,
  canEdit,
  ownerLabel,
  queryKey,
  createLink,
  updateLink,
  deleteLink,
}: ReferenceLinksSectionProps) {
  // The open dialogs, null when closed
  const [editing, setEditing] = useState<ReferenceLink | "new" | null>(null);
  const [deleting, setDeleting] = useState<ReferenceLink | null>(null);

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (link: ReferenceLink) => {
    setEditing(null);
    setDeleting(link);
  };

  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading
        icon={Link2}
        title="Reference Links"
        action={
          canEdit && (
            <Button variant="outline" onClick={() => setEditing("new")} className="h-10">
              <Plus aria-hidden="true" />
              Add
            </Button>
          )
        }
      />
      {links.length > 0 ? (
        <ul className="mt-3">
          {links.map((link) => (
            <ReferenceLinkRow
              key={link.id}
              link={link}
              canEdit={canEdit}
              onEdit={setEditing}
              onDelete={askToDelete}
            />
          ))}
        </ul>
      ) : (
        <EmptyState
          bare
          className="mt-3 rounded-lg border border-dashed border-border px-4 py-6"
          image="icon-empty-links"
          title="No links yet"
          description={`Keep docs, tickets and articles with this ${ownerLabel}.`}
        />
      )}
      <AnimatePresence>
        {editing && (
          <ReferenceLinkFormDialog
            key={editing === "new" ? "new" : editing.id}
            link={editing === "new" ? null : editing}
            ownerLabel={ownerLabel}
            queryKey={queryKey}
            createLink={createLink}
            updateLink={updateLink}
            onClose={() => setEditing(null)}
            onDelete={askToDelete}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleting && (
          <DeleteReferenceLinkDialog
            key={deleting.id}
            link={deleting}
            ownerLabel={ownerLabel}
            queryKey={queryKey}
            deleteLink={deleteLink}
            onClose={() => setDeleting(null)}
          />
        )}
      </AnimatePresence>
    </Reveal>
  );
}
