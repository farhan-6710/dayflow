import { useState } from "react";
import { useEditorState, type Editor } from "@tiptap/react";
import { BubbleMenu } from "@tiptap/react/menus";
import { Bold, Code, Italic, Link2, Strikethrough, type LucideIcon } from "lucide-react";

import { NoteLinkInput } from "@/features/workspace/projects/components/NoteLinkInput";
import { cn } from "@/shared/lib/utils";
import { Button } from "@/shared/ui/button";

type NoteBubbleMenuProps = {
  editor: Editor;
};

type MarkName = "bold" | "italic" | "strike" | "code";

type Mark = { name: MarkName; label: string; icon: LucideIcon; toggle: (editor: Editor) => void };

const MARKS: Mark[] = [
  { name: "bold", label: "Bold", icon: Bold, toggle: (editor) => editor.chain().focus().toggleBold().run() },
  { name: "italic", label: "Italic", icon: Italic, toggle: (editor) => editor.chain().focus().toggleItalic().run() },
  { name: "strike", label: "Strikethrough", icon: Strikethrough, toggle: (editor) => editor.chain().focus().toggleStrike().run() },
  { name: "code", label: "Inline code", icon: Code, toggle: (editor) => editor.chain().focus().toggleCode().run() },
];

/** Formatting for selected text: bold, italic, strikethrough, inline code and a link. */
export function NoteBubbleMenu({ editor }: NoteBubbleMenuProps) {
  const [editingLink, setEditingLink] = useState(false);
  const active = useEditorState({
    editor,
    selector: ({ editor: current }) => ({
      bold: current.isActive("bold"),
      italic: current.isActive("italic"),
      strike: current.isActive("strike"),
      code: current.isActive("code"),
      link: current.isActive("link"),
    }),
  });

  return (
    <BubbleMenu
      editor={editor}
      options={{ placement: "top", offset: 8, onHide: () => setEditingLink(false) }}
      className="z-50 flex items-center gap-0.5 rounded-lg border border-border bg-popover p-1 font-sans text-popover-foreground shadow-md"
    >
      {editingLink ? (
        <NoteLinkInput editor={editor} onDone={() => setEditingLink(false)} />
      ) : (
        <>
          {MARKS.map(({ name, label, icon: Icon, toggle }) => (
            <Button
              key={name}
              type="button"
              variant="ghost"
              size="icon-sm"
              aria-label={label}
              aria-pressed={active[name]}
              className={cn(active[name] && "bg-accent text-foreground")}
              onClick={() => toggle(editor)}
            >
              <Icon aria-hidden="true" />
            </Button>
          ))}
          <span aria-hidden="true" className="mx-0.5 h-5 w-px bg-border" />
          <Button
            type="button"
            variant="ghost"
            className={cn("h-8 px-2.5", active.link && "bg-accent text-foreground")}
            onClick={() => setEditingLink(true)}
          >
            <Link2 aria-hidden="true" />
            Link
          </Button>
        </>
      )}
    </BubbleMenu>
  );
}
