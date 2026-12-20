/** The default of a client: our charcoal button colour, which turns light in dark mode. */
export const CHARCOAL = "#2e2e2e";

/**
 * The colours to choose from for a project or a client. They are stored in `color_hex`: the one place
 * hex values belong (see DESIGN.md). The same as on mobile (`project_colors.dart`).
 */
export const AVATAR_COLORS = [
  { name: "Blue", hex: "#2563eb" },
  { name: "Deep blue", hex: "#1d4ed8" },
  { name: "Teal", hex: "#0891b2" },
  { name: "Green", hex: "#16a34a" },
  { name: "Gold", hex: "#ca8a04" },
  { name: "Red", hex: "#dc2626" },
  { name: "Crimson", hex: "#be123c" },
  { name: "Purple", hex: "#a855f7" },
  { name: "Violet", hex: "#7c3aed" },
  { name: "Stone", hex: "#78716c" },
  { name: "Slate", hex: "#334155" },
  { name: "Charcoal", hex: CHARCOAL },
];

export const DEFAULT_PROJECT_COLOR = AVATAR_COLORS[0].hex;

/** The background of a circle for a stored `color_hex`, and the colour of what is in it. */
export function avatarStyle(colorHex) {
  if (colorHex === CHARCOAL) return { backgroundColor: "var(--primary)", color: "var(--primary-foreground)" };
  return { backgroundColor: colorHex, color: "#ffffff" };
}
