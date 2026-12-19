// True when one of the values contains the search text
export function matchesListingSearch(
  query,
  fields,
) {
  const needle = query.trim().toLowerCase();
  return !needle || fields.some((field) => (field ?? "").toLowerCase().includes(needle));
}
