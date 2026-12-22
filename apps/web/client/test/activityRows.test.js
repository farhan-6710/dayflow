import { expect, test } from "vitest";

import { buildActivityRows } from "@/utils/client-activities/activityRows";

const meeting = {
  id: "m1",
  title: "Kickoff",
  status: "pending",
  project_name: "Website",
  from_date: "2026-12-18",
  from_time: "10:00 AM",
  venue: "online",
  meet_link: "https://meet.google.com/abc",
};

const rowOf = (changes, showProject = false) =>
  buildActivityRows({ tasks: [], meetings: [{ ...meeting, ...changes }] }, showProject).meeting[0];

test("only an open meeting can be joined", () => {
  expect(rowOf({}).meetLink).toBe(meeting.meet_link);
  expect(rowOf({ status: "completed" }).meetLink).toBeNull();
});

test("the project shows only in lists of several projects", () => {
  expect(rowOf({}).meta[0]).toBe("Dec 18, 2026 · 10:00 AM");
  expect(rowOf({}, true).meta[0]).toBe("Website");
});

test("there are no rows before the activities have loaded", () => {
  expect(buildActivityRows(undefined, false)).toEqual({ task: [], meeting: [] });
});
