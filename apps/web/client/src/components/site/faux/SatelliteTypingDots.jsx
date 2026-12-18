import { m } from "framer-motion";

export default function SatelliteTypingDots() {
  return (
    <span className="flex items-center gap-1 py-1">
      {[0, 1, 2].map((dot) => (
        <m.span
          key={dot}
          className="size-1.5 rounded-full bg-muted-foreground/60"
          animate={{ opacity: [0.3, 1, 0.3] }}
          transition={{ duration: 1, repeat: Infinity, delay: dot * 0.15 }}
        />
      ))}
    </span>
  );
}
