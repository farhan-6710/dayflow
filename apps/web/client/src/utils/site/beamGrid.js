/** The hero grid's geometry: where the lines and crossings are, and which crossings beams may use. */

export const DIRECTIONS = [
  { dc: 1, dr: 0 },
  { dc: -1, dr: 0 },
  { dc: 0, dr: 1 },
  { dc: 0, dr: -1 },
];

/** Where the grid's lines are inside the canvas: it is tiled from the horizontal centre and the top. */
export function createGrid(width, height, config) {
  const cell = config.cellSize;
  // A centred background tile starts half a tile left of the middle; the lines are each tile's left edge.
  const originX = ((((width - cell) / 2) % cell) + cell) % cell;
  const clear = { from: (width - config.clearWidth) / 2, to: (width + config.clearWidth) / 2 };
  return { width, height, originX, cell, cols: Math.floor((width - originX) / cell), rows: Math.floor(height / cell), clear };
}

/** Pixel centre of a crossing; the 1px lines are drawn from each tile's edge, so their middle is +0.5. */
export const pixelOf = (grid, node) => ({ x: grid.originX + node.col * grid.cell + 0.5, y: node.row * grid.cell + 0.5 });

/** A crossing a beam may use: on the grid and outside the clear band down the middle. */
// clear: horizontal span beams may not enter, in px.
export function isInsideGrid(grid, node) {
  if (node.col < 0 || node.col > grid.cols || node.row < 0 || node.row > grid.rows) return false;
  const x = grid.originX + node.col * grid.cell;
  return x < grid.clear.from || x > grid.clear.to;
}
export const nextCrossing = (node, dir) => ({ col: node.col + dir.dc, row: node.row + dir.dr });
export const turnDirection = (dir, turn) => (turn === "left" ? { dc: dir.dr, dr: -dir.dc } : { dc: -dir.dr, dr: dir.dc });
