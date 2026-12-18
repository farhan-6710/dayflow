const NOTE_CATEGORY_LABELS = {
  general: "General",
  meeting: "Meeting",
  research: "Research",
  decision: "Decision",
  reference: "Reference",
};

export function noteCategoryLabel(category) {
  return NOTE_CATEGORY_LABELS[category] ?? "No category";
}

export const NOTE_CATEGORY_OPTIONS = [
  { value: "general", label: NOTE_CATEGORY_LABELS.general },
  { value: "meeting", label: NOTE_CATEGORY_LABELS.meeting },
  { value: "research", label: NOTE_CATEGORY_LABELS.research },
  { value: "decision", label: NOTE_CATEGORY_LABELS.decision },
  { value: "reference", label: NOTE_CATEGORY_LABELS.reference },
];
