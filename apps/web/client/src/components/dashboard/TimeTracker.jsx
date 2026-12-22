import { useEffect, useRef, useState } from "react";
import { Pause, Play, RotateCcw, Timer } from "lucide-react";

import PanelHeading from "@/components/shared/PanelHeading";
import FadeIn from "@/components/shared/FadeIn";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

const TICK_MS = 250;

const twoDigits = (value) => value.toString().padStart(2, "0");

// 3723000 becomes "01:02:03"
const formatClock = (elapsedMs) => {
  const seconds = Math.floor(elapsedMs / 1000);
  return `${twoDigits(Math.floor(seconds / 3600))}:${twoDigits(Math.floor(seconds / 60) % 60)}:${twoDigits(seconds % 60)}`;
};

// A plain stopwatch
export default function TimeTracker() {
  const [elapsedMs, setElapsedMs] = useState(0);
  const [running, setRunning] = useState(false);
  const startedAtRef = useRef(0);

  // While running, measure from the start time. Counting ticks would run slow in a background tab
  useEffect(() => {
    if (!running) return;
    const intervalId = window.setInterval(() => setElapsedMs(Date.now() - startedAtRef.current), TICK_MS);
    return () => window.clearInterval(intervalId);
  }, [running]);

  // Starting again after a pause continues from the time already counted
  const toggle = () => {
    if (!running) startedAtRef.current = Date.now() - elapsedMs;
    setRunning(!running);
  };

  const reset = () => {
    setRunning(false);
    setElapsedMs(0);
  };

  let buttonLabel = elapsedMs > 0 ? "Resume" : "Start";
  if (running) buttonLabel = "Pause";

  return (
    <FadeIn as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading icon={Timer} title="Time tracker" />
      <p
        className={cn("mt-3 w-fit font-mono text-4xl tabular-nums", running && "text-brand-gradient")}
        role="timer"
        aria-label={`Elapsed time ${formatClock(elapsedMs)}`}
      >
        {formatClock(elapsedMs)}
      </p>
      <div className="mt-4 flex gap-2">
        <Button size="lg" onClick={toggle}>
          {running ? <Pause aria-hidden="true" /> : <Play aria-hidden="true" />}
          {buttonLabel}
        </Button>
        <Button variant="outline" size="lg" disabled={elapsedMs === 0} onClick={reset}>
          <RotateCcw aria-hidden="true" />
          Reset
        </Button>
      </div>
    </FadeIn>
  );
}
