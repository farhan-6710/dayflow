import { useNavigate } from "react-router";

import NoteMoreActions from "@/components/notes/NoteMoreActions";
import OptionDropdown from "@/components/shared/OptionDropdown";
import SubmitButton from "@/components/shared/SubmitButton";
import UnderlineTabs from "@/components/shared/UnderlineTabs";
import { Button } from "@/components/ui/button";
import { NOTE_CATEGORY_OPTIONS } from "@/constants/notes/noteCategories";
import { NOTE_MODE_OPTIONS } from "@/constants/notes/noteEditor";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { useUnsavedChangesContext } from "@/providers/unsavedChangesContext";

// Preview and Markdown tabs on the left, the category, more actions and Save on the right
// note: null while writing a new note
export default function NoteEditorToolbar({
  note,
  project,
  saving,
  hasUnsavedChanges,
  mode,
  onModeChange,
  category,
  onCategoryChange,
}) {
  const navigate = useNavigate();
  const { askBeforeLeaving } = useUnsavedChangesContext();

  const cancelNewNote = () =>
    askBeforeLeaving({
      proceed: () => navigate(buildProjectPath(project.id)),
      description: "This note hasn't been created yet. Create it, or close without saving.",
    });

  return (
    <div className="flex flex-wrap items-end justify-between gap-x-3 gap-y-2 border-b border-border px-3 pt-2 sm:px-5">
      <UnderlineTabs label="Editing mode" value={mode} onChange={onModeChange} options={NOTE_MODE_OPTIONS} />
      <div className="flex items-center gap-1.5 pb-2">
        <OptionDropdown
          label="Category"
          value={category ?? ""}
          onChange={onCategoryChange}
          options={NOTE_CATEGORY_OPTIONS}
          placeholder="Category"
          disabled={saving || !project.is_active}
          className="w-36"
        />
        {note ? (
          <NoteMoreActions note={note} project={project} />
        ) : (
          <Button type="button" variant="ghost" size="lg" disabled={saving} onClick={cancelNewNote}>
            Cancel
          </Button>
        )}
        <SubmitButton loading={saving} disabled={!project.is_active || !hasUnsavedChanges}>
          {note ? "Save" : "Create note"}
        </SubmitButton>
      </div>
    </div>
  );
}
