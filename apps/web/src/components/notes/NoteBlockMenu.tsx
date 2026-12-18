import type { ChainedCommands, Editor } from "@tiptap/react";
import { FloatingMenu } from "@tiptap/react/menus";
import {
  Code2,
  Heading1,
  Heading2,
  Heading3,
  ImagePlus,
  List,
  ListOrdered,
  Minus,
  Quote,
  Text,
  type LucideIcon,
} from "lucide-react";

type NoteBlockMenuProps = {
  editor: Editor;
  onPickImage: () => void;
};

type Block = { label: string; icon: LucideIcon; apply: (chain: ChainedCommands) => ChainedCommands };

const BLOCKS: Block[] = [
  { label: "Text", icon: Text, apply: (chain) => chain.setParagraph() },
  { label: "Heading 1", icon: Heading1, apply: (chain) => chain.setHeading({ level: 1 }) },
  { label: "Heading 2", icon: Heading2, apply: (chain) => chain.setHeading({ level: 2 }) },
  { label: "Heading 3", icon: Heading3, apply: (chain) => chain.setHeading({ level: 3 }) },
  { label: "Bulleted list", icon: List, apply: (chain) => chain.toggleBulletList() },
  { label: "Numbered list", icon: ListOrdered, apply: (chain) => chain.toggleOrderedList() },
  { label: "Quote", icon: Quote, apply: (chain) => chain.setBlockquote() },
  { label: "Code block", icon: Code2, apply: (chain) => chain.setCodeBlock() },
  { label: "Divider", icon: Minus, apply: (chain) => chain.setHorizontalRule() },
];

/** Removes the "/" the user typed, then runs the chosen block command. */
function clearSlash(editor: Editor): ChainedCommands {
  const { $from } = editor.state.selection;
  return editor.chain().focus().deleteRange({ from: $from.start(), to: $from.end() });
}

/** Notion-style block picker: opens when an empty line holds only "/". Typing anything else closes it. */
export default function NoteBlockMenu({ editor, onPickImage }: NoteBlockMenuProps) {
  const itemClass =
    "flex w-full items-center gap-2.5 rounded-md px-2 py-1.5 text-left outline-none hover:bg-accent focus-visible:bg-accent";

  return (
    <FloatingMenu
      editor={editor}
      options={{ placement: "bottom-start", offset: 6 }}
      shouldShow={({ state }) => {
        const { $from, empty } = state.selection;
        return empty && $from.parent.type.name === "paragraph" && $from.parent.textContent === "/";
      }}
      className="z-50 w-52 rounded-lg border border-border bg-popover p-1 font-sans text-sm text-popover-foreground shadow-md"
    >
      <p className="px-2 py-1 text-xs text-muted-foreground">Blocks</p>
      {BLOCKS.map(({ label, icon: Icon, apply }) => (
        <button key={label} type="button" className={itemClass} onClick={() => apply(clearSlash(editor)).run()}>
          <Icon className="size-4 text-muted-foreground" aria-hidden="true" />
          {label}
        </button>
      ))}
      <button
        type="button"
        className={itemClass}
        onClick={() => {
          clearSlash(editor).run();
          onPickImage();
        }}
      >
        <ImagePlus className="size-4 text-muted-foreground" aria-hidden="true" />
        Image
      </button>
    </FloatingMenu>
  );
}
