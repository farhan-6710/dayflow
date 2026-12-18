import js from "@eslint/js";
import globals from "globals";
import reactHooks from "eslint-plugin-react-hooks";
import reactRefresh from "eslint-plugin-react-refresh";
import { defineConfig, globalIgnores } from "eslint/config";

export default defineConfig([
  globalIgnores(["dist", "src-tauri"]),
  {
    files: ["**/*.{js,jsx,mjs}"],
    extends: [
      js.configs.recommended,
      reactHooks.configs.flat.recommended,
      reactRefresh.configs.vite,
    ],
    languageOptions: {
      globals: globals.browser,
      parserOptions: { ecmaFeatures: { jsx: true } },
    },
  },
  {
    // config and scripts run in Node or Bun
    files: ["*.js", "scripts/**"],
    languageOptions: { globals: globals.node },
  },
  {
    // shadcn ui files export variants alongside components
    files: ["src/components/ui/**/*.jsx"],
    rules: { "react-refresh/only-export-components": "off" },
  },
  {
    // route files export route objects next to the lazy pages
    files: ["src/app/routes/*.jsx"],
    rules: { "react-refresh/only-export-components": "off" },
  },
]);
