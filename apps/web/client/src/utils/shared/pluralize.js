// "1 task", "5 tasks", "0 tasks"
export function pluralize(count, noun) {
  return `${count} ${noun}${count === 1 ? "" : "s"}`;
}
