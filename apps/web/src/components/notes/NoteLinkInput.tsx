import { useState, type KeyboardEvent } from "react";
import type { Editor } from "@tiptap/react";
import { Check, Unlink } from "lucide-react";

import { Button } from "@/components/ui/button";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";
import { showToast } from "@/utils/shared/showToast";

type NoteLinkInputProps = {
  editor: Editor;
  onDone: () => void;
};

/** Link field inside the selection menu: Enter links the selected text, an empty field removes the link. */
export default function NoteLinkInput({ editor, onDone }: NoteLinkInputProps) {
  const current = editor.getAttributes("link").href;
  const [url, setUrl] = useState(typeof current === "string" ? current : "");

  const apply = () => {
    if (!url.trim()) {
      editor.chain().focus().extendMarkRange("link").unsetLink().run();
      onDone();
      return;
    }
    const href = safeExternalHref(url);
    if (!href) {
      showToast("error", "Use a web address (https://…) or a mailto: link.");
      return;
    }
    editor.chain().focus().extendMarkRange("link").setLink({ href }).run();
    onDone();
  };

  const handleKeyDown = (event: KeyboardEvent<HTMLInputElement>) => {
    if (event.key === "Enter") {
      // The editor sits inside the note form: Enter must link, not save.
      event.preventDefault();
      apply();
    }
    if (event.key === "Escape") {
      event.preventDefault();
      editor.commands.focus();
      onDone();
    }
  };

  return (
    <div className="flex items-center gap-1">
      <input
        autoFocus
        value={url}
        onChange={(event) => setUrl(event.target.value)}
        onKeyDown={handleKeyDown}
        placeholder="Paste a link…"
        aria-label="Link address"
        className="h-8 w-56 min-w-0 rounded-md bg-transparent px-2 text-sm outline-none placeholder:text-muted-foreground"
      />
      <Button type="button" variant="ghost" size="icon-sm" aria-label="Apply link" onClick={apply}>
        <Check aria-hidden="true" />
      </Button>
      {current && (
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label="Remove link"
          onClick={() => {
            editor.chain().focus().extendMarkRange("link").unsetLink().run();
            onDone();
          }}
        >
          <Unlink aria-hidden="true" />
        </Button>
      )}
    </div>
  );
}
