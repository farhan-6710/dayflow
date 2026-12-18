import { useEffect, useState } from "react";

import { cn } from "@/lib/utils";

const TYPE_MS = 70;

/** Types `text` one character at a time once `run` turns on. */
export default function TypedText({ text, run }: { text: string; run: boolean }) {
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
