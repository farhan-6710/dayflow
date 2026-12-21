#!/usr/bin/env node
// Generates apps/mobile/lib/theme/app_colors.dart from shared/brand/theme.json.
// Usage: bun run theme:generate   (writes this and theme.css)
//        node scripts/generate-theme-dart.mjs --check  (exit 1 if the output is stale)
import { readFileSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..", "..");
const SOURCE = join(ROOT, "shared", "brand", "theme.json");
const OUT_FILE = join(ROOT, "apps", "mobile", "lib", "theme", "app_colors.dart");
const CHECK = process.argv.includes("--check");

const theme = JSON.parse(readFileSync(SOURCE, "utf8"));

// The Flutter palette names, each with its theme.json name. "mobile" names are only in the app.
const PALETTE = [
  ["background", "background"],
  ["foreground", "foreground"],
  ["card", "card"],
  ["raised", "mobile.raised"],
  ["field", "mobile.field"],
  ["primary", "primary"],
  ["primaryForeground", "primary-foreground"],
  ["muted", "muted"],
  ["mutedForeground", "muted-foreground"],
  ["border", "border"],
  ["shine", "shine"],
  ["shadow", "mobile.shadow"],
  ["brand", "brand"],
  ["onBrand", "brand-foreground"],
  ["brandText", "brand-text"],
  ["brandTextEnd", "mobile.brand-text-end"],
  ["brandSoft", "brand-soft"],
  ["success", "success"],
  ["successText", "success-text"],
  ["destructive", "destructive"],
];

/** "#rrggbb" or "#rrggbbaa" as a Dart Color, which puts the alpha first. */
const color = (hex) => {
  const value = hex.replace("#", "").toUpperCase();
  const alpha = value.length === 8 ? value.slice(6) : "FF";
  return `Color(0x${alpha}${value.slice(0, 6)})`;
};

const valueOf = (mode, name) =>
  name.startsWith("mobile.") ? theme[mode].mobile[name.slice(7)] : theme[mode].colors[name];

const palette = (mode) =>
  PALETTE.map(([dart, name]) => `    ${dart}: ${color(valueOf(mode, name))},`).join("\n");

// The gradient runs from our orange to amber.
const [, amber] = theme.shared["brand-gradient"].match(/#[0-9a-f]{6}/gi);

// "dart format off" keeps `dart format .` from rewrapping lines, which would fail --check.
const dart = `// Generated from shared/brand/theme.json by apps/web/client/scripts/generate-theme-dart.mjs. Do not edit.
// dart format off

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// The values of both themes. Edit shared/brand/theme.json, then run bun run theme:generate.
abstract final class AppColors {
  /// Our orange, the same in both themes, and where its gradient ends.
  static const brand = ${color(theme.light.colors.brand)};
  static const amber = ${color(amber)};

  static const light = AppPalette(
${palette("light")}
  );

  static const dark = AppPalette(
${palette("dark")}
  );
}
`;

if (CHECK) {
  const current = existsSync(OUT_FILE) ? readFileSync(OUT_FILE, "utf8").replaceAll("\r\n", "\n") : "";
  if (current !== dart) {
    console.error("Stale Flutter colours, run bun run theme:generate");
    process.exit(1);
  }
  console.log("Flutter colours are up to date");
} else {
  writeFileSync(OUT_FILE, dart);
  console.log(`wrote ${OUT_FILE}`);
}
