import { useRef, type Dispatch, type SetStateAction } from "react";
import { EditorContent } from "@tiptap/react";

import NoteBlockMenu from "@/components/notes/NoteBlockMenu";
import NoteBubbleMenu from "@/components/notes/NoteBubbleMenu";
import { NOTE_IMAGE_TYPES, NOTE_PROSE_CLASS } from "@/constants/notes/noteEditor";
import { useMarkdownEditor } from "@/hooks/notes/useMarkdownEditor";

type NotePreviewEditorProps = {
  value: string;
  editable: boolean;
  onChange: Dispatch<SetStateAction<string>>;
};

/** Preview tab: the note rendered and still editable, Notion-style. Markdown shortcuts, "/" for blocks, a menu on selected text, images by paste, drop or picker. */
export default function NotePreviewEditor({ value, editable, onChange }: NotePreviewEditorProps) {
  const { editor, insertImages } = useMarkdownEditor({ content: value, editable, onChange });
  const fileInput = useRef<HTMLInputElement>(null);

  if (!editor) {
    return null;
  }

  return (
    <>
      {editable && (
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
      )}
      <EditorContent editor={editor} className={NOTE_PROSE_CLASS} />
    </>
  );
}
