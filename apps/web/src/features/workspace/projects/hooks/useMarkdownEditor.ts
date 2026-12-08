import Image from "@tiptap/extension-image";
import { Markdown } from "@tiptap/markdown";
import type { EditorView } from "@tiptap/pm/view";
import { Placeholder } from "@tiptap/extensions";
import { useEffect, type Dispatch, type SetStateAction } from "react";
import { useEditor } from "@tiptap/react";
import StarterKit from "@tiptap/starter-kit";

import { NOTE_PREVIEW_PLACEHOLDER } from "@/features/workspace/projects/constants/noteEditor";
import { imageAltText, imageFiles, insertOnOwnLine, uploadNoteImages } from "@/features/workspace/projects/utils/uploadNoteImages";
import { useAuth } from "@/shared/hooks/useAuth";
import { safeExternalHref } from "@/shared/utils/safeExternalHref";

type UseMarkdownEditorOptions = {
  /** The note body in Markdown. */
  content: string;
  editable: boolean;
  /** The note body's state setter, so an upload that ends after this tab closes still lands in the text. */
  onChange: Dispatch<SetStateAction<string>>;
};

/** The Preview tab's Tiptap editor: reads and writes Markdown; pasted, dropped or picked images upload into the note. */
export function useMarkdownEditor({ content, editable, onChange }: UseMarkdownEditorOptions) {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  function uploadImages(view: EditorView, list: FileList | null | undefined, position?: number): boolean {
    const files = imageFiles(list);
    if (files.length === 0) return false;
    void uploadNoteImages(userId, files, (src, file) => {
      // Switched to the Markdown tab (or left) while the upload ran: add it to the end of the text instead.
      if (view.isDestroyed) {
        onChange((current) => insertOnOwnLine(current, current.length, `![${imageAltText(file)}](${src})`));
        return;
      }
      const node = view.state.schema.nodes.image.create({ src, alt: imageAltText(file) });
      const { tr, doc } = view.state;
      view.dispatch(position === undefined ? tr.replaceSelectionWith(node) : tr.insert(Math.min(position, doc.content.size), node));
    });
    return true;
  }

  const editor = useEditor({
    content,
    contentType: "markdown",
    editable,
    extensions: [
      StarterKit.configure({
        heading: { levels: [1, 2, 3] },
        // Underline has no Markdown form, so it is left out.
        underline: false,
        link: { openOnClick: false, autolink: true, defaultProtocol: "https", isAllowedUri: (url) => Boolean(safeExternalHref(url)) },
      }),
      Image,
      Placeholder.configure({
        placeholder: ({ node }) => (node.type.name === "heading" ? `Heading ${node.attrs.level}` : NOTE_PREVIEW_PLACEHOLDER),
      }),
      // `breaks` keeps the single line breaks of notes written before Markdown.
      Markdown.configure({ markedOptions: { breaks: true } }),
    ],
    editorProps: {
      attributes: { "aria-label": "Note body" },
      handlePaste: (view, event) => uploadImages(view, event.clipboardData?.files),
      handleDrop: (view, event, _slice, moved) =>
        !moved && uploadImages(view, event.dataTransfer?.files, view.posAtCoords({ left: event.clientX, top: event.clientY })?.pos),
    },
    onUpdate: ({ editor: current }) => onChange(current.getMarkdown()),
  });

  // The body can change from outside, when an upload started in the Markdown tab finishes after switching here.
  useEffect(() => {
    if (editor && !editor.isDestroyed && content !== editor.getMarkdown()) {
      editor.commands.setContent(content, { contentType: "markdown", emitUpdate: false });
    }
  }, [editor, content]);

  return {
    editor,
    insertImages: (list: FileList | null) => {
      if (editor) uploadImages(editor.view, list);
    },
  };
}
