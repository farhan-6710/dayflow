export const TASK_STATUS_LABELS = {
  todo: "To do",
  done: "Completed",
  missed: "Missed",
};

/** Tokens per DESIGN.md: to do muted, done green, missed destructive. */
export const TASK_STATUS_DOT_CLASS = {
  todo: "bg-muted-foreground/60",
  done: "bg-success-text",
  missed: "bg-destructive",
};

/** The light tint behind a status, in the colour of its dot. */
export const TASK_STATUS_CHIP_CLASS = {
  todo: "bg-muted-foreground/15",
  done: "bg-success/15",
  missed: "bg-destructive/15",
};

export const TASK_PRIORITY_LABELS = {
  low: "Low",
  medium: "Medium",
  high: "High",
};

export const TASK_STATUS_OPTIONS = [
  { value: "todo", label: TASK_STATUS_LABELS.todo },
  { value: "done", label: TASK_STATUS_LABELS.done },
  { value: "missed", label: TASK_STATUS_LABELS.missed },
];

export const TASK_PRIORITY_OPTIONS = [
  { value: "low", label: TASK_PRIORITY_LABELS.low },
  { value: "medium", label: TASK_PRIORITY_LABELS.medium },
  { value: "high", label: TASK_PRIORITY_LABELS.high },
];
