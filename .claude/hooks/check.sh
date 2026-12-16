#!/bin/bash
# Stop hook: checks Claude's changes before it finishes.
# - Changed source files stay within 120 lines (generated files are exempt).
# - Each package with changed files passes typecheck and lint (skipped until `bun install` has run).
# Exit code 2 sends the problems back to Claude to fix. No changes means no checks.

input=$(cat)
# Already continuing because of this hook: let Claude stop rather than loop.
printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null | sort -u \
  | grep -E '\.(ts|tsx|js|jsx|mjs|dart)$' \
  | grep -Ev '(^|/)(components/ui|node_modules|\.next|dist|build)/|\.generated\.|\.g\.dart$|\.d\.ts$' )
[ -z "$changed" ] && exit 0

problems=""
while IFS= read -r f; do
  [ -f "$f" ] || continue
  lines=$(wc -l < "$f" | tr -d ' ')
  [ "$lines" -gt 120 ] && problems+="- $f has $lines lines (limit 120). Split it by responsibility.\n"
done <<< "$changed"

# Packages are folders with a package.json; the deepest one owns each changed file.
packages=$(git ls-files 'package.json' '*/package.json' | grep -v node_modules | xargs -n1 dirname | sort -r)
for pkg in $packages; do
  files=""
  while IFS= read -r f; do
    owner=""
    for p in $packages; do
      if [ "$p" = "." ] || [[ "$f" == "$p/"* ]]; then owner="$p"; break; fi
    done
    [ "$owner" = "$pkg" ] || continue
    [[ "$f" == *.dart ]] && continue
    [ -f "$f" ] && files+="${f#"$pkg"/} "
  done <<< "$changed"
  [ -z "$files" ] && continue
  [ -d "$pkg/node_modules" ] || continue
  if grep -q '"typecheck"' "$pkg/package.json"; then
    out=$(cd "$pkg" && bun run typecheck 2>&1) || problems+="- Typecheck failed in $pkg:\n$(printf '%s' "$out" | tail -25)\n"
  fi
  if ls "$pkg"/eslint.config.* >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    out=$(cd "$pkg" && bunx eslint --no-warn-ignored $files 2>&1) || problems+="- Lint failed in $pkg:\n$(printf '%s' "$out" | tail -25)\n"
  fi
done

[ -z "$problems" ] && exit 0
printf 'Fix these before finishing:\n%b' "$problems" >&2
exit 2
