import { describe, expect, test } from "vitest";

import { safeNextPath } from "@/utils/auth/authUrlParams";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";

describe("safeNextPath", () => {
  test("keeps a path of this site", () => {
    expect(safeNextPath("/workspace/settings?tab=email", "/home")).toBe("/workspace/settings?tab=email");
  });

  test.each([null, "", "settings", "https://evil.com", "//evil.com", "/\\evil.com"])("does not follow %j", (next) => {
    expect(safeNextPath(next, "/home")).toBe("/home");
  });
});

describe("safeExternalHref", () => {
  test("keeps web and mail links", () => {
    expect(safeExternalHref("http://dayflow.app")).toBe("http://dayflow.app");
    expect(safeExternalHref("mailto:hi@dayflow.app")).toBe("mailto:hi@dayflow.app");
  });

  test("adds https when it is missing", () => {
    expect(safeExternalHref("  dayflow.app/docs ")).toBe("https://dayflow.app/docs");
  });

  test.each(["javascript:alert(1)", "JavaScript:alert(1)", "data:text/html,hi", "", "not a link"])("refuses %j", (url) => {
    expect(safeExternalHref(url)).toBeUndefined();
  });
});
