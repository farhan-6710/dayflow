// True when one of the values contains the search text
export function matchesTableSearch(
  query,
  fields,
) {
  const searchText = query.trim().toLowerCase();
  return !searchText || fields.some((field) => (field ?? "").toLowerCase().includes(searchText));
}
