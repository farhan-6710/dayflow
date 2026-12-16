#!/usr/bin/env bun
// Generates apps/mobile/lib/constants/brand_manifest.dart from brand_manifest.ts (repo root).
// Runs with Bun, which imports TypeScript directly.
// Usage: bun run brand:generate   (write)
//        bun scripts/generate-brand-dart.mjs --check  (exit 1 if output is stale)
import { readFileSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { BRAND as manifest } from "../../../brand_manifest.ts";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
const OUT_FILE = join(ROOT, "apps", "mobile", "lib", "constants", "brand_manifest.dart");
const CHECK = process.argv.includes("--check");

/** Dart string literal: JSON escaping is valid Dart here; `$` is escaped so Dart does not interpolate it. */
const dartString = (value) => JSON.stringify(value).replaceAll("$", "\\$");

const constants = [
  ["name", manifest.name],
  ["tagline", manifest.tagline],
  ["description", manifest.description],
  ["siteUrl", manifest.siteUrl],
  ["workspacePortalLabel", manifest.portals.workspace.label],
  ["clientPortalLabel", manifest.portals.client.label],
];

// "dart format off" keeps `dart format .` from rewrapping lines, which would fail --check.
const dart = `// Generated from brand_manifest.ts by apps/web/scripts/generate-brand-dart.mjs. Do not edit.
// dart format off

/// Brand copy for the Flutter app. Edit brand_manifest.ts, then run bun run brand:generate.
abstract final class BrandManifest {
${constants.map(([name, value]) => `  static const ${name} = ${dartString(value)};`).join("\n")}
}
`;

if (CHECK) {
  const current = existsSync(OUT_FILE) ? readFileSync(OUT_FILE, "utf8").replaceAll("\r\n", "\n") : "";
  if (current !== dart) {
    console.error("Stale brand output, run bun run brand:generate");
    process.exit(1);
  }
  console.log("brand output is up to date");
} else {
  writeFileSync(OUT_FILE, dart);
  console.log(`wrote ${OUT_FILE}`);
}
