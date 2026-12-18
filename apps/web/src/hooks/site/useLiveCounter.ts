import { useEffect, useState } from "react";

/** Ticks while on screen and motion is allowed; held still otherwise. */
export function useLiveCounter(stepMs: number, active: boolean) {
  const [count, setCount] = useState(0);
  useEffect(() => {
    if (!active) return;
    const id = window.setInterval(() => setCount((value) => value + 1), stepMs);
    return () => window.clearInterval(id);
  }, [active, stepMs]);
  return count;
}
