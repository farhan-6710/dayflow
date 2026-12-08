import { useRef, type Dispatch, type SetStateAction } from "react";
import { EditorContent } from "@tiptap/react";

import { NoteBlockMenu } from "@/features/workspace/projects/components/NoteBlockMenu";
import { NoteBubbleMenu } from "@/features/workspace/projects/components/NoteBubbleMenu";
import { NOTE_IMAGE_TYPES, NOTE_PROSE_CLASS } from "@/features/workspace/projects/constants/noteEditor";
import { useMarkdownEditor } from "@/features/workspace/projects/hooks/useMarkdownEditor";

type NotePreviewEditorProps = {
  value: string;
  editable: boolean;
  onChange: Dispatch<SetStateAction<string>>;
};

/** Preview tab: the note rendered and still editable, Notion-style. Markdown shortcuts, "/" for blocks, a menu on selected text, images by paste, drop or picker. */
export function NotePreviewEditor({ value, editable, onChange }: NotePreviewEditorProps) {
  const { editor, insertImages } = useMarkdownEditor({ content: value, editable, onChange });
  const fileInput = useRef<HTMLInputElement>(null);

  if (!editor) {
    return null;
  }

  return (
    <>
      {editable ? (
        <>
          <NoteBubbleMenu editor={editor} />
          <NoteBlockMenu editor={editor} onPickImage={() => fileInput.current?.click()} />
          <input
            ref={fileInput}
            type="file"
            accept={NOTE_IMAGE_TYPES.join(",")}
            multiple
            hidden
            onChange={(event) => {
              insertImages(event.target.files);
              event.target.value = "";
            }}
          />
        </>
      ) : null}
      <EditorContent editor={editor} className={NOTE_PROSE_CLASS} />
    </>
  );
}
