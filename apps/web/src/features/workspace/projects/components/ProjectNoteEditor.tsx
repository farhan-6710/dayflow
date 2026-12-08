import { useState } from "react";

import { NoteEditorToolbar } from "@/features/workspace/projects/components/NoteEditorToolbar";
import { NoteMarkdownSource } from "@/features/workspace/projects/components/NoteMarkdownSource";
import { NotePreviewEditor } from "@/features/workspace/projects/components/NotePreviewEditor";
import type { NoteEditMode } from "@/features/workspace/projects/constants/noteEditor";
import { DEFAULT_NOTE_MODE } from "@/features/workspace/projects/constants/noteEditor";
import { useNoteEditor } from "@/features/workspace/projects/hooks/useNoteEditor";
import type { ProjectNoteEditorProps } from "@/features/workspace/projects/types/components";
import { Reveal } from "@/shared/components/Reveal";
import { panelClassName } from "@/shared/constants/layoutStyles";
import { cn } from "@/shared/lib/utils";

/** A focused writing page: title, then the body as Markdown source or as a rendered Preview (both edit the same text). */
export function ProjectNoteEditor({
  note,
  canEdit,
  onSave,
  onCreated,
  onDuplicate,
  onDelete,
  onDiscard,
}: ProjectNoteEditorProps) {
  const editor = useNoteEditor({ note, onSave, onCreated });
  const [mode, setMode] = useState<NoteEditMode>(DEFAULT_NOTE_MODE);

  return (
    <Reveal>
      <form onSubmit={editor.handleSubmit} className={cn(panelClassName, "flex min-h-[36rem] min-w-0 flex-col")}>
        <NoteEditorToolbar
          isDraft={!note}
          canEdit={canEdit}
          saving={editor.saving}
          isDirty={editor.isDirty}
          mode={mode}
          onModeChange={setMode}
          category={editor.category}
          onCategoryChange={editor.setCategory}
          onDuplicate={() => editor.confirmIfDirty({ proceed: onDuplicate })}
          onDelete={onDelete}
          onCancel={() =>
            editor.confirmIfDirty({
              proceed: onDiscard,
              description: "This note hasn't been created yet. Create it, or close without saving.",
            })
          }
        />
        <div className="mx-auto flex w-full max-w-3xl flex-1 flex-col gap-4 px-5 py-8 sm:px-10 sm:py-10">
          <input
            value={editor.title}
            onChange={(event) => editor.setTitle(event.target.value)}
            placeholder="Untitled"
            aria-label="Note title"
            autoFocus={!note}
            readOnly={!canEdit}
            className="w-full min-w-0 bg-transparent font-heading text-4xl leading-tight outline-none placeholder:text-muted-foreground/60"
          />
          {/* Only one view is mounted; Preview starts again from the latest text each time it opens. */}
          {mode === "markdown" ? (
            <NoteMarkdownSource value={editor.body} editable={canEdit} onChange={editor.setBody} />
          ) : (
            <NotePreviewEditor value={editor.body} editable={canEdit} onChange={editor.setBody} />
          )}
        </div>
      </form>
    </Reveal>
  );
}
