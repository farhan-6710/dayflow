import { NOTE_SOURCE_PLACEHOLDER } from "@/constants/notes/noteEditor";
import { imageAltText, imageFiles, insertOnOwnLine, uploadNoteImages } from "@/utils/notes/uploadNoteImages";
import { useAuth } from "@/hooks/auth/useAuth";
import { Textarea } from "@/components/ui/textarea";

/** Markdown tab: the note's raw Markdown. Pasted or dropped images upload and go in as `![name](link)` at the cursor. */
// onChange: the note body's state setter, so uploads that finish later insert into the latest text.
export default function NoteMarkdownSource({ value, editable, onChange }) {
  const { user } = useAuth();

  const uploadAtCursor = (textarea, files) => {
    // Each image lands after the one before it, starting at the cursor.
    let position = textarea.selectionEnd;
    void uploadNoteImages(user?.id ?? "", files, (url, file) => {
      const snippet = `![${imageAltText(file)}](${url})`;
      const at = position;
      position += snippet.length + 2;
      onChange((current) => insertOnOwnLine(current, at, snippet));
    });
  };

  const handlePaste = (event) => {
    const files = imageFiles(event.clipboardData.files);
    if (files.length === 0) return;
    event.preventDefault();
    uploadAtCursor(event.currentTarget, files);
  };

  const handleDrop = (event) => {
    const files = imageFiles(event.dataTransfer.files);
    if (files.length === 0) return;
    event.preventDefault();
    uploadAtCursor(event.currentTarget, files);
  };

  return (
    <Textarea
      value={value}
      onChange={(event) => onChange(event.target.value)}
      onPaste={editable ? handlePaste : undefined}
      onDrop={editable ? handleDrop : undefined}
      placeholder={NOTE_SOURCE_PLACEHOLDER}
      aria-label="Note body in Markdown"
      readOnly={!editable}
      spellCheck
      className="min-h-72 flex-1 resize-none rounded-none border-0 bg-transparent p-0 font-mono text-sm leading-7 shadow-none focus-visible:ring-0 md:text-sm dark:bg-transparent"
    />
  );
}
