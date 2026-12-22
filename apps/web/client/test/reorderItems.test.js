import { expect, test } from "vitest";

import { reorderItems } from "@/utils/shared/reorderItems";

const items = [
  { id: "a", sort_order: 1 },
  { id: "b", sort_order: 2 },
  { id: "c", sort_order: 3 },
  { id: "d", sort_order: 4 },
];

test("saves the new order", () => {
  expect(reorderItems(items, ["d", "a", "b", "c"]).orderedIds).toEqual(["d", "a", "b", "c"]);
});

test("rows hidden by a search keep their place", () => {
  expect(reorderItems(items, ["d", "b"]).orderedIds).toEqual(["a", "d", "c", "b"]);
});

test("rows get the numbers of their new places", () => {
  expect(reorderItems(items, ["d", "b"]).items.map((item) => `${item.id}${item.sort_order}`)).toEqual(["a1", "d2", "c3", "b4"]);
});

test("the list it was given stays the same", () => {
  reorderItems(items, ["d", "c", "b", "a"]);

  expect(items.map((item) => item.id)).toEqual(["a", "b", "c", "d"]);
});
