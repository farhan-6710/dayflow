import { ExternalLink, Pencil, Trash2 } from "lucide-react";

import RowActionsMenu from "@/components/shared/RowActionsMenu";
import type { ReferenceLink } from "@/types/reference-links/referenceLink";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";

type ReferenceLinkRowProps = {
  link: ReferenceLink;
  canEdit: boolean;
  onEdit: (link: ReferenceLink) => void;
  onDelete: (link: ReferenceLink) => void;
};

export default function ReferenceLinkRow({ link, canEdit, onEdit, onDelete }: ReferenceLinkRowProps) {
  const label = link.label?.trim();
  const name = label || link.url;

  // Undefined when the saved address is not a safe web address
  const href = safeExternalHref(link.url);

  return (
    <li className="flex items-center gap-1 border-b border-border py-2 last:border-b-0">
      <div className="min-w-0 flex-1">
        {href ? (
          <a
            href={href}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex max-w-full items-center gap-1.5 text-sm underline-offset-4 hover:underline"
          >
            <span className="truncate">{name}</span>
            <ExternalLink className="size-3.5 shrink-0 text-muted-foreground" aria-hidden="true" />
          </a>
        ) : (
          <p className="truncate text-sm">{name}</p>
        )}
        {label && <p className="truncate text-xs text-muted-foreground">{link.url}</p>}
      </div>
      {canEdit && (
        <RowActionsMenu
          label={`Actions for ${name}`}
          actions={[
            { label: "Edit", icon: Pencil, onSelect: () => onEdit(link) },
            { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(link) },
          ]}
        />
      )}
    </li>
  );
}
