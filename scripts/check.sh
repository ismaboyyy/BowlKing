#!/usr/bin/env bash
# Runs every project check on the whole project: spelling, final newline, format, analyzer, tests.
# Used by hand and by the pre-commit hook, so both always run the same checks.
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

if command -v cspell >/dev/null 2>&1; then
  echo "check: spelling..."
  # Tracked and untracked files that are not git-ignored, and that still exist on disk.
  git ls-files -z --cached --others --exclude-standard | while IFS= read -r -d '' file; do
    [ -e "$file" ] && printf '%s\0' "$file"
  done | xargs -0 cspell --no-progress --no-must-find-files || {
    echo "check: spelling issues found. Fix them, or add valid words to cspell.json." >&2
    exit 1
  }
else
  echo "check: cspell not installed, spelling check skipped. Install: npm i -g cspell @cspell/dict-fr-fr" >&2
fi

echo "check: final newline..."
# Non-empty text files that do not end with a newline. Skips the same generated and
# third-party folders as cspell.json.
missing="$(git ls-files -z --cached --others --exclude-standard | while IFS= read -r -d '' file; do
  case "$file" in
    (todo-vanilla/* | game/assets/* | game/android/* | game/ios/* | game/linux/* | game/macos/* | game/web/* | game/windows/* | docs/report/images/* | docs/report/annexes/* | *.pdf) continue ;;
  esac
  if [ -s "$file" ] && grep -Iq . "$file" && [ -n "$(tail -c1 "$file")" ]; then
    echo "  $file"
  fi
done)"
if [ -n "$missing" ]; then
  echo "check: these files do not end with a newline:" >&2
  printf '%s\n' "$missing" >&2
  exit 1
fi

cd game

echo "check: format..."
dart format --output=none --set-exit-if-changed lib test preview || {
  echo "check: format check failed. Run 'dart format lib test preview' and check again." >&2
  exit 1
}

echo "check: flutter analyze..."
flutter analyze

echo "check: flutter test..."
flutter test

# TODOs left in the code (report only, never blocks)
todos="$(grep -rn "TODO" lib test preview || true)"
if [ -n "$todos" ]; then
  echo "check: TODOs in the code:"
  printf '%s\n' "$todos" | sed 's/^/  /'
fi

echo "check: all checks passed."
