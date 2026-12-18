export const NOTE_CATEGORIES = ["general", "meeting", "research", "decision", "reference"];

export const NOTE_CATEGORY_LABELS = {
  general: "General",
  meeting: "Meeting",
  research: "Research",
  decision: "Decision",
  reference: "Reference",
};

export function isNoteCategory(value) {
  return NOTE_CATEGORIES.includes(value);
}

export function noteCategoryLabel(category) {
  return isNoteCategory(category) ? NOTE_CATEGORY_LABELS[category] : "No category";
}

export const NOTE_CATEGORY_OPTIONS = NOTE_CATEGORIES.map((category) => ({
  value: category,
  label: NOTE_CATEGORY_LABELS[category],
}));
