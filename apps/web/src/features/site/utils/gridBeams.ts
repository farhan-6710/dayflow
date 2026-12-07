import type { GridBeamsConfig } from "@/features/site/constants/heroBeams";
import { makeGrid } from "@/features/site/utils/beamGrid";
import { draw, toRgb } from "@/features/site/utils/beamDraw";
import { advance, waiting } from "@/features/site/utils/beamMotion";

/** Longest frame step, so a background tab coming back doesn't teleport the beams. */
const MAX_FRAME_MS = 50;

/**
 * Runs the beams on `canvas` until the returned cleanup is called. Follows the canvas's size and pixel
 * ratio, pauses while it is off screen, and colours the beams with the `--chart-1` token.
 */
export function startGridBeams(canvas: HTMLCanvasElement, config: GridBeamsConfig): () => void {
  const ctx = canvas.getContext("2d");
  if (!ctx) return () => undefined;

  const rgb = toRgb(ctx, getComputedStyle(canvas).getPropertyValue("--chart-1").trim());
  let grid = makeGrid(1, 1, config);
  let beams = Array.from({ length: config.count }, () => waiting(config, true));
  let frame = 0;
  let last = 0;
  let visible = true;

  const resize = () => {
    const ratio = window.devicePixelRatio || 1;
    const { width, height } = canvas.getBoundingClientRect();
    canvas.width = Math.round(width * ratio);
    canvas.height = Math.round(height * ratio);
    ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
    grid = makeGrid(width, height, config);
    // Beams on the old grid may sit outside the new one: start them again.
    beams = beams.map(() => waiting(config, true));
  };

  const tick = (time: number) => {
    const ms = last ? Math.min(time - last, MAX_FRAME_MS) : 0;
    last = time;
    beams = beams.map((beam) => advance(beam, grid, config, ms));
    ctx.clearRect(0, 0, grid.width, grid.height);
    ctx.lineWidth = config.lineWidth;
    ctx.lineCap = "round";
    ctx.shadowBlur = config.glow;
    ctx.shadowColor = `rgba(${rgb}, 0.9)`;
    beams.forEach((beam) => draw(ctx, beam, grid, config, rgb));
    frame = visible ? requestAnimationFrame(tick) : 0;
  };

  const resizer = new ResizeObserver(resize);
  resizer.observe(canvas);
  const watcher = new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting;
    if (visible && !frame) {
      last = 0;
      frame = requestAnimationFrame(tick);
    }
  });
  watcher.observe(canvas);
  resize();
  frame = requestAnimationFrame(tick);

  return () => {
    cancelAnimationFrame(frame);
    resizer.disconnect();
    watcher.disconnect();
  };
}
