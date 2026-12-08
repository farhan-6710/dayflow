/** Matches the `note-images` bucket limits in migration 006. */
export const NOTE_IMAGE_TYPES = ["image/png", "image/jpeg", "image/gif", "image/webp"];
export const NOTE_IMAGE_MAX_BYTES = 5 * 1024 * 1024;

/** Two views of the same Markdown text: the raw source, and the rendered note (editable too). */
export type NoteEditMode = "markdown" | "preview";

export const DEFAULT_NOTE_MODE: NoteEditMode = "markdown";

export const NOTE_MODE_OPTIONS: { value: NoteEditMode; label: string }[] = [
  { value: "markdown", label: "Markdown" },
  { value: "preview", label: "Preview" },
];

export const NOTE_PREVIEW_PLACEHOLDER = "Write, or type \"/\" for blocks…";
export const NOTE_SOURCE_PLACEHOLDER = "Write in Markdown: # Heading, - list, 1. steps, **bold**, [text](https://…). Paste or drop images.";

/** Reading styles for the editor's content (Tiptap renders plain HTML tags inside `.tiptap`). */
export const NOTE_PROSE_CLASS = [
  "font-serif text-[0.95rem] leading-7",
  "[&_.tiptap]:min-h-72 [&_.tiptap]:outline-none",
  "[&_p]:my-1.5",
  "[&_h1]:mt-6 [&_h1]:mb-2 [&_h1]:font-heading [&_h1]:text-3xl [&_h1]:leading-tight",
  "[&_h2]:mt-5 [&_h2]:mb-1.5 [&_h2]:font-heading [&_h2]:text-2xl [&_h2]:leading-snug",
  "[&_h3]:mt-4 [&_h3]:mb-1 [&_h3]:font-sans [&_h3]:text-xl",
  "[&_ul]:my-1.5 [&_ul]:list-disc [&_ul]:pl-6 [&_ol]:my-1.5 [&_ol]:list-decimal [&_ol]:pl-6",
  "[&_li]:my-0.5 [&_li]:marker:text-muted-foreground [&_li_p]:my-0",
  "[&_blockquote]:my-3 [&_blockquote]:border-l-2 [&_blockquote]:border-foreground/30 [&_blockquote]:pl-4 [&_blockquote]:text-muted-foreground",
  "[&_code]:rounded [&_code]:bg-muted [&_code]:px-1.5 [&_code]:py-0.5 [&_code]:text-[0.85em]",
  "[&_pre]:my-3 [&_pre]:overflow-x-auto [&_pre]:rounded-lg [&_pre]:bg-muted [&_pre]:p-4 [&_pre_code]:bg-transparent [&_pre_code]:p-0",
  "[&_hr]:my-6 [&_hr]:border-border",
  "[&_a]:underline [&_a]:underline-offset-4",
  "[&_img]:my-3 [&_img]:max-w-full [&_img]:rounded-lg [&_img.ProseMirror-selectednode]:ring-2 [&_img.ProseMirror-selectednode]:ring-ring",
  "[&_.is-empty]:before:pointer-events-none [&_.is-empty]:before:float-left [&_.is-empty]:before:h-0",
  "[&_.is-empty]:before:text-muted-foreground [&_.is-empty]:before:content-[attr(data-placeholder)]",
].join(" ");
