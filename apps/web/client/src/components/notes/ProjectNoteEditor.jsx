import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import NoteEditorToolbar from "@/components/notes/NoteEditorToolbar";
import NoteMarkdownTab from "@/components/notes/NoteMarkdownTab";
import NotePreviewTab from "@/components/notes/NotePreviewTab";
import FadeIn from "@/components/shared/FadeIn";
import TabFadeIn from "@/components/shared/TabFadeIn";
import { DEFAULT_NOTE_MODE } from "@/constants/notes/noteEditor";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useWarnBeforeLeaving } from "@/hooks/unsaved-changes/useWarnBeforeLeaving";
import { cn } from "@/lib/utils";
import { createNote, updateNote } from "@/services/notes/notesService";
import { showToast } from "@/utils/shared/showToast";

// A focused writing page: the title, then the body as Markdown or as a preview you can also edit
// note: null writes a new note
export default function ProjectNoteEditor({ note, project }) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  // A new note starts in the General category
  const [title, setTitle] = useState(note?.title ?? "");
  const [body, setBody] = useState(note?.body ?? "");
  const [category, setCategory] = useState(note ? note.category : "general");
  const [mode, setMode] = useState(DEFAULT_NOTE_MODE);

  // A new note always counts as unsaved
  const hasUnsavedChanges =
    !note || title !== note.title || body !== (note.body ?? "") || category !== note.category;

  // Check the title. Update the note, or create a new one. The page then shows the saved text
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!title.trim()) {
        throw new Error("Give the note a title.");
      }

      const noteToSave = { title: title.trim(), body: body.trim() || null, category };
      return note ? updateNote(note.id, noteToSave) : createNote({ project_id: project.id, ...noteToSave });
    },
    onSuccess: (saved) => {
      if (note) queryClient.setQueryData(QUERY_KEYS.NOTE(note.id), saved);
      showToast("success", note ? "Note saved." : "Note created.");
    },
    onError: (error) => showToast("error", error.message),
  });

  const { leaveWithoutAsking } = useWarnBeforeLeaving({
    id: "project-note-editor",
    hasUnsavedChanges,
    isCreate: !note,
    onSave: saveMutation.mutateAsync,
  });

  // A created note opens on its own page
  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate(undefined, {
      onSuccess: (saved) => {
        if (note) return;
        leaveWithoutAsking(() => navigate(buildProjectNotePath(project.id, saved.id), { replace: true }));
      },
    });
  };

  return (
    <FadeIn>
      <form onSubmit={onSubmit} className={cn(panelClassName, "flex min-h-[36rem] min-w-0 flex-col")}>
        <NoteEditorToolbar
          note={note}
          project={project}
          saving={saveMutation.isPending}
          hasUnsavedChanges={hasUnsavedChanges}
          mode={mode}
          onModeChange={setMode}
          category={category}
          onCategoryChange={setCategory}
        />
        <div className="mx-auto flex w-full max-w-3xl flex-1 flex-col gap-4 px-5 py-8 sm:px-10 sm:py-10">
          <input
            value={title}
            onChange={(event) => setTitle(event.target.value)}
            placeholder="Untitled"
            aria-label="Note title"
            autoFocus={!note}
            readOnly={!project.is_active}
            className="w-full min-w-0 bg-transparent font-heading text-4xl leading-tight outline-none placeholder:text-muted-foreground/60"
          />
          {/* Only one view is open at a time. Both edit the same text */}
          <TabFadeIn tab={mode} className="flex flex-1 flex-col">
            {mode === "markdown" ? (
              <NoteMarkdownTab value={body} editable={project.is_active} onChange={setBody} />
            ) : (
              <NotePreviewTab value={body} editable={project.is_active} onChange={setBody} />
            )}
          </TabFadeIn>
        </div>
      </form>
    </FadeIn>
  );
}
