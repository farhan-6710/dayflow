import { format } from "date-fns";
import { CalendarPlus, Clock, Folder, Info } from "lucide-react";

import { DetailsPanel } from "@/shared/components/DetailsPanel";
import { noteCategoryLabel } from "@/shared/constants/noteCategories";
import type { Note } from "@/shared/types/types";

function formatDate(value: string) {
  return format(new Date(value), "MMM d, yyyy");
}

/** The note's category and dates, in the note page's side rail. */
export function NoteDetailsPanel({ note }: { note: Note }) {
  return (
    <DetailsPanel
      icon={Info}
      title="Note Details"
      rows={[
        {
          icon: Folder,
          label: "Category",
          value: <span className="rounded-full bg-muted px-2.5 py-0.5 text-xs">{noteCategoryLabel(note.category)}</span>,
        },
        { icon: CalendarPlus, label: "Created", value: formatDate(note.created_at) },
        { icon: Clock, label: "Last Updated", value: formatDate(note.updated_at) },
      ]}
    />
  );
}
