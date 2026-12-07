import type { GridBeamsConfig } from "@/features/site/constants/heroBeams";

/** The hero grid's geometry: where the lines and crossings are, and which crossings beams may use. */

export type Node = { col: number; row: number };
export type Dir = { dc: number; dr: number };
export type Turn = "left" | "right" | null;

/** Where the grid's lines are inside the canvas: it is tiled from the horizontal centre and the top. */
export type Grid = {
  width: number;
  height: number;
  originX: number;
  cell: number;
  cols: number;
  rows: number;
  /** Horizontal span beams may not enter, in px. */
  clear: { from: number; to: number };
};

export const DIRS: Dir[] = [
  { dc: 1, dr: 0 },
  { dc: -1, dr: 0 },
  { dc: 0, dr: 1 },
  { dc: 0, dr: -1 },
];

export function makeGrid(width: number, height: number, config: GridBeamsConfig): Grid {
  const cell = config.cellSize;
  // A centred background tile starts half a tile left of the middle; the lines are each tile's left edge.
  const originX = ((((width - cell) / 2) % cell) + cell) % cell;
  const clear = { from: (width - config.clearWidth) / 2, to: (width + config.clearWidth) / 2 };
  return { width, height, originX, cell, cols: Math.floor((width - originX) / cell), rows: Math.floor(height / cell), clear };
}

/** Pixel centre of a crossing; the 1px lines are drawn from each tile's edge, so their middle is +0.5. */
export const pointOf = (grid: Grid, node: Node) => ({ x: grid.originX + node.col * grid.cell + 0.5, y: node.row * grid.cell + 0.5 });
/** A crossing a beam may use: on the grid and outside the clear band down the middle. */
export function inside(grid: Grid, node: Node) {
  if (node.col < 0 || node.col > grid.cols || node.row < 0 || node.row > grid.rows) return false;
  const x = grid.originX + node.col * grid.cell;
  return x < grid.clear.from || x > grid.clear.to;
}
export const step = (node: Node, dir: Dir): Node => ({ col: node.col + dir.dc, row: node.row + dir.dr });
export const turnOf = (dir: Dir, turn: "left" | "right"): Dir => (turn === "left" ? { dc: dir.dr, dr: -dir.dc } : { dc: -dir.dr, dr: dir.dc });
