// The "3/5" and "2 still open" parts of a card on the client dashboard
export function getProgress(items: { status: string }[], noun: string) {
  const doneCount = items.filter((item) => item.status === "completed").length;
  const openCount = items.length - doneCount;
  const value = `${doneCount}/${items.length}`;

  if (items.length === 0) {
    return { value, description: `No ${noun} yet` };
  }
  if (openCount === 0) {
    return { value, description: `All ${noun} are completed` };
  }
  return { value, description: `${openCount} still open` };
}
