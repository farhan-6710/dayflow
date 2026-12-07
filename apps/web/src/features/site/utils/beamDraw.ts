import type { GridBeamsConfig } from "@/features/site/constants/heroBeams";
import { pointOf, type Grid } from "@/features/site/utils/beamGrid";
import type { Beam } from "@/features/site/utils/beamMotion";

export function draw(ctx: CanvasRenderingContext2D, beam: Beam, grid: Grid, config: GridBeamsConfig, rgb: string) {
  if (beam.state === "waiting" || !beam.path.length) return;
  const last = pointOf(grid, beam.path[beam.path.length - 1]);
  const head = { x: last.x + beam.dir.dc * beam.progress, y: last.y + beam.dir.dr * beam.progress };
  const peak = config.opacity * beam.fade;
  const alphaAt = (distance: number) => peak * Math.max(0, 1 - distance / beam.trail) ** 1.4;

  // Walk back from the head along the visited crossings, one stroke per segment, fading with distance.
  let from = head;
  let distance = 0;
  for (let index = beam.path.length - 1; index >= 0 && distance < beam.trail; index -= 1) {
    const to = pointOf(grid, beam.path[index]);
    const length = Math.abs(to.x - from.x) + Math.abs(to.y - from.y);
    const reach = Math.min(length, beam.trail - distance);
    if (reach > 0) {
      const end = { x: from.x + ((to.x - from.x) / length) * reach, y: from.y + ((to.y - from.y) / length) * reach };
      const gradient = ctx.createLinearGradient(from.x, from.y, end.x, end.y);
      gradient.addColorStop(0, `rgba(${rgb}, ${alphaAt(distance)})`);
      gradient.addColorStop(1, `rgba(${rgb}, ${alphaAt(distance + reach)})`);
      ctx.strokeStyle = gradient;
      ctx.beginPath();
      ctx.moveTo(from.x, from.y);
      ctx.lineTo(end.x, end.y);
      ctx.stroke();
    }
    distance += reach;
    from = to;
  }

  ctx.fillStyle = `rgba(${rgb}, ${peak})`;
  ctx.beginPath();
  ctx.arc(head.x, head.y, config.headRadius, 0, Math.PI * 2);
  ctx.fill();
}

/** Resolves a CSS colour (hex or named) to "r, g, b" through the canvas, which normalises it to hex. */
export function toRgb(ctx: CanvasRenderingContext2D, color: string) {
  ctx.fillStyle = color;
  const hex = String(ctx.fillStyle);
  if (!hex.startsWith("#") || hex.length !== 7) return "242, 106, 75";
  return [1, 3, 5].map((start) => parseInt(hex.slice(start, start + 2), 16)).join(", ");
}
