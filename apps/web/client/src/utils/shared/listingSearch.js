export function matchesListingSearch(
  query,
  fields,
) {
  const needle = query.trim().toLowerCase();
  return !needle || fields.some((field) => (field ?? "").toLowerCase().includes(needle));
}
