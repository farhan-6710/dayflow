// Keep the active or inactive rows. "all" puts the active ones first
export function filterByActiveStatus(
  items,
  filter,
) {
  if (filter === "all") {
    return [...items].sort((a, b) => Number(b.is_active) - Number(a.is_active));
  }
  return items.filter((item) => item.is_active === (filter === "active"));
}
