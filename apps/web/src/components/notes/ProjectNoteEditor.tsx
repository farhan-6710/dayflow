import { useState, type FormEvent } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import NoteEditorToolbar from "@/components/notes/NoteEditorToolbar";
import NoteMarkdownSource from "@/components/notes/NoteMarkdownSource";
import NotePreviewEditor from "@/components/notes/NotePreviewEditor";
import Reveal from "@/components/shared/Reveal";
import { DEFAULT_NOTE_MODE, type NoteEditMode } from "@/constants/notes/noteEditor";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useRegisterUnsavedChanges } from "@/hooks/unsaved-changes/useRegisterUnsavedChanges";
import { cn } from "@/lib/utils";
import { createNote, updateNote } from "@/services/notes/notesService";
import type { Note } from "@/types/notes/note";
import type { Project } from "@/types/projects/project";
import { showToast } from "@/utils/shared/showToast";

type ProjectNoteEditorProps = {
  /** Null writes a new note */
  note: Note | null;
  project: Project;
};

// A focused writing page: the title, then the body as Markdown or as a preview you can also edit
export default function ProjectNoteEditor({ note, project }: ProjectNoteEditorProps) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  // A new note starts in the General category
  const [title, setTitle] = useState(note?.title ?? "");
  const [body, setBody] = useState(note?.body ?? "");
  const [category, setCategory] = useState(note ? note.category : "general");
  const [mode, setMode] = useState<NoteEditMode>(DEFAULT_NOTE_MODE);

  // A new note always counts as unsaved
  const isDirty =
    !note || title !== note.title || body !== (note.body ?? "") || category !== note.category;

  // Update the note, or create a new one. The page then shows the saved text
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = { title: title.trim(), body: body.trim() || null, category };
      return note ? updateNote(note.id, input) : createNote(project.user_id, { project_id: project.id, ...input });
    },
    onSuccess: (saved) => {
      if (note) queryClient.setQueryData(QUERY_KEYS.NOTE(note.id), saved);
      showToast("success", note ? "Note saved." : "Note created.");
    },
    onError: () => showToast("error", "Couldn't save the note. Please try again."),
  });

  // Check the title, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!title.trim()) {
      showToast("error", "Give the note a title.");
      throw new Error("The note title is required.");
    }
    return saveMutation.mutateAsync();
  };

  const { leaveWithoutPrompt } = useRegisterUnsavedChanges({
    id: "project-note-editor",
    isDirty,
    isCreate: !note,
    onSave: async () => {
      await save();
    },
  });

  // A created note opens on its own page. The user has already seen an error as a toast
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    save()
      .then((saved) => {
        if (note) return;
        return leaveWithoutPrompt(() => navigate(buildProjectNotePath(project.id, saved.id), { replace: true }));
      })
      .catch(() => undefined);
  };

  return (
    <Reveal>
      <form onSubmit={onSubmit} className={cn(panelClassName, "flex min-h-[36rem] min-w-0 flex-col")}>
        <NoteEditorToolbar
          note={note}
          project={project}
          saving={saveMutation.isPending}
          isDirty={isDirty}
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
          {mode === "markdown" ? (
            <NoteMarkdownSource value={body} editable={project.is_active} onChange={setBody} />
          ) : (
            <NotePreviewEditor value={body} editable={project.is_active} onChange={setBody} />
          )}
        </div>
      </form>
    </Reveal>
  );
}
