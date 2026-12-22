import { useEffect, useState } from "react";

import { cn } from "@/lib/utils";

const TYPED_EMAIL = "you@studio.com";

const TYPE_MS = 70;

/** Types `text` one character at a time once `run` turns on. */
function TypedText({ text, run }) {
  const [count, setCount] = useState(0);
  useEffect(() => {
    if (!run || count >= text.length) return;
    const id = window.setTimeout(() => setCount(count + 1), TYPE_MS);
    return () => window.clearTimeout(id);
  }, [run, count, text]);
  return (
    <>
      {text.slice(0, count)}
      <span className={cn("ml-px inline-block h-3.5 w-px translate-y-0.5 bg-foreground", count >= text.length && "animate-pulse")} />
    </>
  );
}

export default function SignUpScene({ step }) {
  const typed = step >= 1;
  return (
    <div className="grid w-full gap-2">
      <div className="rounded-md border border-border bg-card px-2.5 py-2 text-[13px] text-foreground">
        <TypedText text={TYPED_EMAIL} run={typed} />
      </div>
      <span className="justify-self-start rounded-md bg-primary px-3 py-1.5 text-xs text-primary-foreground">Create workspace</span>
    </div>
  );
}
