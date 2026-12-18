export const TASK_STATUS_LABELS = {
  todo: "To do",
  in_progress: "In progress",
  done: "Completed",
  missed: "Missed",
};

/** Tokens per DESIGN.md: to do muted, in progress coral, done green, missed destructive. */
export const TASK_STATUS_DOT_CLASS = {
  todo: "bg-muted-foreground/60",
  in_progress: "bg-chart-1",
  done: "bg-success",
  missed: "bg-destructive",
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
  { value: "missed", label: TASK_STATUS_LABELS.missed },
];

export const TASK_PRIORITY_OPTIONS = [
  { value: "low", label: TASK_PRIORITY_LABELS.low },
  { value: "medium", label: TASK_PRIORITY_LABELS.medium },
  { value: "high", label: TASK_PRIORITY_LABELS.high },
];
