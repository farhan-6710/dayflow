export const TASK_STATUS_LABELS = {
  todo: "To do",
  in_progress: "In progress",
  done: "Completed",
  overdue: "Overdue",
};

/** Tokens per DESIGN.md: to do muted, in progress orange, done green, overdue destructive. */
export const TASK_STATUS_DOT_CLASS = {
  todo: "bg-muted-foreground/60",
  in_progress: "bg-brand",
  done: "bg-success-text",
  overdue: "bg-destructive",
};

/** The light tint behind a status, in the colour of its dot. */
export const TASK_STATUS_CHIP_CLASS = {
  todo: "bg-muted-foreground/15",
  in_progress: "bg-brand/15",
  done: "bg-success/15",
  overdue: "bg-destructive/15",
};

export const TASK_PRIORITY_LABELS = {
  low: "Low",
  medium: "Medium",
  high: "High",
};

export const TASK_STATUS_OPTIONS = [
  { value: "todo", label: TASK_STATUS_LABELS.todo },
  { value: "in_progress", label: TASK_STATUS_LABELS.in_progress },
  { value: "done", label: TASK_STATUS_LABELS.done },
  { value: "overdue", label: TASK_STATUS_LABELS.overdue },
];

export const TASK_PRIORITY_OPTIONS = [
  { value: "low", label: TASK_PRIORITY_LABELS.low },
  { value: "medium", label: TASK_PRIORITY_LABELS.medium },
  { value: "high", label: TASK_PRIORITY_LABELS.high },
];
