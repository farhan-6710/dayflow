import type { GridBeamsConfig } from "@/features/site/constants/heroBeams";
import { DIRS, inside, step, turnOf, type Dir, type Grid, type Node, type Turn } from "@/features/site/utils/beamGrid";

/** How each beam waits, starts, wanders the grid and fades out. */

export type Beam = {
  state: "waiting" | "running" | "fading";
  /** Crossings visited, oldest first; the head is between the last one and the next along `dir`. */
  path: Node[];
  dir: Dir;
  lastTurn: Turn;
  /** Distance travelled along the current segment, in px. */
  progress: number;
  speed: number;
  trail: number;
  segmentsLeft: number;
  /** Opacity multiplier while fading out, 1 to 0. */
  fade: number;
  /** Time left before a waiting beam starts, in ms. */
  wait: number;
};

/** Random tries at finding a start crossing outside the clear band before waiting for the next round. */
const SPAWN_TRIES = 24;

const between = (range: { min: number; max: number }) => range.min + Math.random() * (range.max - range.min);
const pick = <T,>(items: T[]) => items[Math.floor(Math.random() * items.length)];

export function waiting(config: GridBeamsConfig, first = false): Beam {
  const delay = between(config.respawnDelay);
  return {
    state: "waiting",
    path: [],
    dir: DIRS[0],
    lastTurn: null,
    progress: 0,
    speed: 0,
    trail: 0,
    segmentsLeft: 0,
    fade: 1,
    // On the first frame, spread the starts so the beams don't all appear together.
    wait: first ? Math.random() * delay * 2 : delay,
  };
}

export function randomStart(grid: Grid, config: GridBeamsConfig): Node | null {
  const topRow = Math.floor(grid.rows * config.spawnRows.top);
  const bottomRow = Math.max(topRow, Math.floor(grid.rows * config.spawnRows.bottom));
  for (let attempt = 0; attempt < SPAWN_TRIES; attempt += 1) {
    const node = { col: Math.floor(Math.random() * (grid.cols + 1)), row: topRow + Math.floor(Math.random() * (bottomRow - topRow + 1)) };
    if (inside(grid, node)) return node;
  }
  return null;
}

export function spawn(grid: Grid, config: GridBeamsConfig): Beam {
  const node = randomStart(grid, config);
  // No room beside the clear band (a narrow screen): try again after the usual pause.
  if (!node) return waiting(config);
  const options = DIRS.filter((dir) => inside(grid, step(node, dir)));
  return {
    state: "running",
    path: [node],
    dir: options.length ? pick(options) : DIRS[0],
    lastTurn: null,
    progress: 0,
    speed: between(config.speed),
    trail: between(config.trailLength),
    segmentsLeft: Math.round(between(config.segments)),
    fade: 1,
    wait: 0,
  };
}

/** At a crossing: carry on, or turn, preferring the opposite turn to the last one for a zigzag. */
export function chooseDirection(grid: Grid, config: GridBeamsConfig, at: Node, dir: Dir, lastTurn: Turn): { dir: Dir; lastTurn: Turn } {
  const valid = (next: Dir) => inside(grid, step(at, next));
  const turns = (["left", "right"] as const).filter((turn) => valid(turnOf(dir, turn)));
  const straight = valid(dir);

  if (turns.length && (!straight || Math.random() < config.turnChance)) {
    const zig = lastTurn === "left" ? "right" : lastTurn === "right" ? "left" : null;
    const turn = zig && turns.includes(zig) && Math.random() < config.zigzag ? zig : pick(turns);
    return { dir: turnOf(dir, turn), lastTurn: turn };
  }
  if (straight) return { dir, lastTurn };
  return { dir: { dc: -dir.dc, dr: -dir.dr }, lastTurn: null };
}

export function advance(beam: Beam, grid: Grid, config: GridBeamsConfig, ms: number): Beam {
  if (beam.state === "waiting") {
    const wait = beam.wait - ms;
    return wait > 0 ? { ...beam, wait } : spawn(grid, config);
  }

  const fade = beam.state === "fading" ? beam.fade - ms / config.fadeMs : beam.fade;
  if (fade <= 0) return waiting(config);

  let { path, dir, lastTurn, segmentsLeft, state } = beam;
  let progress = beam.progress + (beam.speed * ms) / 1000;
  const keep = Math.ceil(beam.trail / grid.cell) + 2;

  while (progress >= grid.cell) {
    progress -= grid.cell;
    const reached = step(path[path.length - 1], dir);
    path = [...path, reached].slice(-keep);
    segmentsLeft -= 1;
    if (segmentsLeft <= 0) state = "fading";
    ({ dir, lastTurn } = chooseDirection(grid, config, reached, dir, lastTurn));
  }
  return { ...beam, path, dir, lastTurn, progress, segmentsLeft, state, fade };
}
