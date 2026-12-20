import { cn } from "@/lib/utils";

/** Grid lines are the text colour at this strength, so they read the same on the light and dark backgrounds. */
const GRID_LINE = "color-mix(in oklab, var(--foreground) 7%, transparent)";

/**
 * Decorative grid of thin lines for a section background. Lines are drawn from the theme's foreground
 * colour, so they follow light and dark mode, and fade out radially from `focus` so edges stay calm.
 * Place inside a `relative` parent; content above it needs `relative` too.
 */
// cellSize: side of one grid square in px.
// focus: where the grid is strongest before fading out, as a CSS position ("top", "center", "50% 30%").
export default function GridBackground({ cellSize = 64, focus = "top", className }) {
  const fade = `radial-gradient(ellipse 70% 60% at ${focus}, black 20%, transparent 75%)`;
  const style = {
    backgroundImage: `linear-gradient(to right, ${GRID_LINE} 1px, transparent 1px), linear-gradient(to bottom, ${GRID_LINE} 1px, transparent 1px)`,
    backgroundSize: `${cellSize}px ${cellSize}px`,
    backgroundPosition: "center top",
    maskImage: fade,
    WebkitMaskImage: fade,
  };

  return <div aria-hidden="true" className={cn("pointer-events-none absolute inset-0", className)} style={style} />;
}
