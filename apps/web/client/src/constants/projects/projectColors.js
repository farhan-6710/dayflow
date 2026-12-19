/**
 * Stored per project in `color_hex`: the one place hex values belong (see DESIGN.md).
 * A preset is only a key: it shows as its softer theme shade (`--project-*` in theme.json), which follows
 * light and dark mode. Any other colour shows as stored. The same as on mobile (`project_colors.dart`).
 */
export const PROJECT_COLOR_PRESETS = [
  "#ff7e21",
  "#e25505",
  "#3b82f6",
  "#10b981",
  "#8b5cf6",
  "#ec4899",
  "#f59e0b",
];

export const DEFAULT_PROJECT_COLOR = PROJECT_COLOR_PRESETS[0];

const PRESET_TOKENS = {
  "#ff7e21": "var(--project-tangerine)",
  "#e25505": "var(--project-rust)",
  "#3b82f6": "var(--project-blue)",
  "#10b981": "var(--project-emerald)",
  "#8b5cf6": "var(--project-violet)",
  "#ec4899": "var(--project-rose)",
  "#f59e0b": "var(--project-amber)",
};

/** The colour to show for a stored `color_hex`. */
export function resolveProjectColor(colorHex) {
  const stored = colorHex?.trim().toLowerCase() || DEFAULT_PROJECT_COLOR;
  return PRESET_TOKENS[stored] ?? stored;
}
