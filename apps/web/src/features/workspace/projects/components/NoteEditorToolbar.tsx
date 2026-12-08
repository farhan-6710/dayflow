import { Copy, Trash2 } from "lucide-react";

import type { NoteEditMode } from "@/features/workspace/projects/constants/noteEditor";
import { NOTE_MODE_OPTIONS } from "@/features/workspace/projects/constants/noteEditor";
import { OptionDropdown } from "@/shared/components/OptionDropdown";
import { RowActionsMenu } from "@/shared/components/RowActionsMenu";
import { SubmitButton } from "@/shared/components/SubmitButton";
import { UnderlineTabs } from "@/shared/components/UnderlineTabs";
import { isNoteCategory, NOTE_CATEGORIES, NOTE_CATEGORY_LABELS, type NoteCategory } from "@/shared/constants/noteCategories";
import { Button } from "@/shared/ui/button";

const categoryOptions = NOTE_CATEGORIES.map((category) => ({ value: category, label: NOTE_CATEGORY_LABELS[category] }));

type NoteEditorToolbarProps = {
  isDraft: boolean;
  canEdit: boolean;
  saving: boolean;
  isDirty: boolean;
  mode: NoteEditMode;
  onModeChange: (mode: NoteEditMode) => void;
  category: NoteCategory | null;
  onCategoryChange: (category: NoteCategory | null) => void;
  onDuplicate: () => void;
  onDelete: () => void;
  onCancel: () => void;
};

/** Mode switch on the left; category, more actions and Save on the right. */
export function NoteEditorToolbar(props: NoteEditorToolbarProps) {
  const { isDraft, canEdit, saving, isDirty, mode, onModeChange, category, onCategoryChange } = props;
  const actions = [
    ...(canEdit ? [{ label: "Duplicate", icon: Copy, onSelect: props.onDuplicate }] : []),
    { label: "Delete", icon: Trash2, destructive: true, onSelect: props.onDelete },
  ];

  return (
    <div className="flex flex-wrap items-end justify-between gap-x-3 gap-y-2 border-b border-border px-3 pt-2 sm:px-5">
      <UnderlineTabs label="Editing mode" value={mode} onChange={onModeChange} options={NOTE_MODE_OPTIONS} />
      <div className="flex items-center gap-1.5 pb-2">
        <OptionDropdown
          label="Category"
          value={category ?? ""}
          onChange={(next) => onCategoryChange(isNoteCategory(next) ? next : null)}
          options={categoryOptions}
          placeholder="Category"
          disabled={saving || !canEdit}
          className="w-36"
        />
        {isDraft ? (
          <Button type="button" variant="ghost" size="lg" disabled={saving} onClick={props.onCancel}>
            Cancel
          </Button>
        ) : (
          <RowActionsMenu label="More note actions" actions={actions} />
        )}
        <SubmitButton loading={saving} disabled={!canEdit || (!isDraft && !isDirty)}>
          {isDraft ? "Create note" : "Save"}
        </SubmitButton>
      </div>
    </div>
  );
}
