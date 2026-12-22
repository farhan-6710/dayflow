import { DIRECTIONS, isInsideGrid, nextCrossing, turnDirection } from "@/utils/site/beamGrid";

/** How each beam waits, starts, wanders the grid and fades out. */

/** Random tries at finding a start crossing outside the clear band before waiting for the next round. */
const SPAWN_TRIES = 24;

const OPPOSITE_TURN = { left: "right", right: "left" };

const between = (range) => range.min + Math.random() * (range.max - range.min);
const pick = (items) => items[Math.floor(Math.random() * items.length)];

export function createWaitingBeam(config, first = false) {
  const delay = between(config.respawnDelay);
  return {
    state: "waiting",
    path: [],
    dir: DIRECTIONS[0],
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

function randomStart(grid, config) {
  const topRow = Math.floor(grid.rows * config.spawnRows.top);
  const bottomRow = Math.max(topRow, Math.floor(grid.rows * config.spawnRows.bottom));
  for (let attempt = 0; attempt < SPAWN_TRIES; attempt += 1) {
    const node = { col: Math.floor(Math.random() * (grid.cols + 1)), row: topRow + Math.floor(Math.random() * (bottomRow - topRow + 1)) };
    if (isInsideGrid(grid, node)) return node;
  }
  return null;
}

function startBeam(grid, config) {
  const node = randomStart(grid, config);
  // No room beside the clear band (a narrow screen): try again after the usual pause.
  if (!node) return createWaitingBeam(config);
  const options = DIRECTIONS.filter((dir) => isInsideGrid(grid, nextCrossing(node, dir)));
  return {
    state: "running",
    path: [node],
    dir: options.length ? pick(options) : DIRECTIONS[0],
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
function chooseDirection(grid, config, at, dir, lastTurn) {
  const valid = (next) => isInsideGrid(grid, nextCrossing(at, next));
  const turns = (["left", "right"]).filter((turn) => valid(turnDirection(dir, turn)));
  const straight = valid(dir);

  if (turns.length && (!straight || Math.random() < config.turnChance)) {
    const opposite = OPPOSITE_TURN[lastTurn];
    const turn = turns.includes(opposite) && Math.random() < config.zigzag ? opposite : pick(turns);
    return { dir: turnDirection(dir, turn), lastTurn: turn };
  }
  if (straight) return { dir, lastTurn };
  return { dir: { dc: -dir.dc, dr: -dir.dr }, lastTurn: null };
}

// path: crossings visited, oldest first; the head is between the last one and the next along `dir`.
// progress: distance travelled along the current segment, in px.
// fade: opacity multiplier while fading out, 1 to 0.
// wait: time left before a waiting beam starts, in ms.
export function moveBeam(beam, grid, config, ms) {
  if (beam.state === "waiting") {
    const wait = beam.wait - ms;
    return wait > 0 ? { ...beam, wait } : startBeam(grid, config);
  }

  const fade = beam.state === "fading" ? beam.fade - ms / config.fadeMs : beam.fade;
  if (fade <= 0) return createWaitingBeam(config);

  let { path, dir, lastTurn, segmentsLeft, state } = beam;
  let progress = beam.progress + (beam.speed * ms) / 1000;
  const keep = Math.ceil(beam.trail / grid.cell) + 2;

  while (progress >= grid.cell) {
    progress -= grid.cell;
    const reached = nextCrossing(path[path.length - 1], dir);
    path = [...path, reached].slice(-keep);
    segmentsLeft -= 1;
    if (segmentsLeft <= 0) state = "fading";
    ({ dir, lastTurn } = chooseDirection(grid, config, reached, dir, lastTurn));
  }
  return { ...beam, path, dir, lastTurn, progress, segmentsLeft, state, fade };
}
