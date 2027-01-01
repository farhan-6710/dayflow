/**
 * Hero grid beams: orange light that runs along the grid lines and zigzags at the crossings.
 * Tune the effect here; `GridBeams` and `utils/site/gridBeams.js` read nothing else.
 */

export const HERO_BEAMS = {
  /** Side of one grid square in px. The hero grid uses the same value, so beams sit on its lines. */
  cellSize: 64,
  /** How many beams can be on the grid at once. */
  count: 10,
  /** Travel speed of a beam's head, in px per second (each beam picks a value in the range). */
  speed: { min: 110, max: 190 },
  /** Length of the glowing tail behind the head, in px. */
  trailLength: { min: 140, max: 260 },
  /** Stroke width of the tail, in px. The grid lines are 1px, so a little wider reads as lit. */
  lineWidth: 1.5,
  /** Radius of the bright dot at the head, in px. */
  headRadius: 2,
  /** Glow blur around the tail and head, in px. 0 turns the glow off. */
  glow: 12,
  /** Peak opacity of a beam, 0 to 1. */
  opacity: 1,
  /** Chance of turning at each crossing, 0 (always straight) to 1 (always turn). */
  turnChance: 0.55,
  /** Chance that a turn goes the opposite way to the last one, which makes the staircase zigzag. */
  zigzag: 0.75,
  /** Grid segments a beam travels before it fades out and a new one starts elsewhere. */
  segments: { min: 8, max: 18 },
  /** Fade-out time at the end of a beam's run, in ms. */
  fadeMs: 700,
  /** Pause before a faded beam starts again somewhere new, in ms. */
  respawnDelay: { min: 300, max: 1800 },
  /**
   * Width in px of a band down the middle that beams never enter, so the heading and description stay
   * clear. Beams run only in the columns left and right of it; on screens narrower than this, none show.
   */
  clearWidth: 800,
  /** Where beams may start, as fractions of the hero's height (the grid fades out lower down). */
  spawnRows: { top: 0, bottom: 0.7 },
  /** Soft edge for the beam layer, so beams fade with the grid instead of stopping at a hard line. */
  mask: "radial-gradient(ellipse 85% 75% at top, black 40%, transparent 90%)",
};
