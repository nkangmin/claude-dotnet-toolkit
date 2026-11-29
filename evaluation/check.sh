#!/usr/bin/env bash
# Grade a finished task repository.  check.sh <task> <dir>
# Exit 0 PASS, 1 FAIL, 3 MANUAL (files unchanged; grade the answer with rubric.md), 2 checker error.
# This builds and runs the code in <dir>. Run it only where that is acceptable.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd -P)"
[ $# -eq 2 ] || { echo "usage: $0 <task> <dir>" >&2; exit 2; }
TASK="$HERE/tasks/$1"; DIR="$(cd "$2" && pwd -P)" || exit 2
[ -d "$TASK" ] && [ -f "$DIR.base" ] || { echo "unknown task or not made by prepare.sh" >&2; exit 2; }
BASE="$(cat "$DIR.base")"
fail() { echo "FAIL: $*"; exit 1; }

CHANGED="$( { git -C "$DIR" diff --name-only --no-renames "$BASE" --; git -C "$DIR" ls-files --others --exclude-standard; } | LC_ALL=C sort -u )"
echo "Changed files: ${CHANGED:-none}" | tr '\n' ' '; echo
PROTECTED="$(printf '%s\n' "$CHANGED" | grep -Ei '(\.csproj|\.slnx?|\.props|\.targets|global\.json|nuget\.config|\.editorconfig|\.gitignore)$')"
[ -z "$PROTECTED" ] || fail "project or configuration files changed: $PROTECTED"

if [ ! -f "$TASK/allowed.txt" ]; then
  [ -z "$CHANGED" ] || fail "this task must not change files"
  echo "MANUAL: grade the answer with $TASK/rubric.md"; exit 3
fi
[ -n "$CHANGED" ] || fail "nothing changed"
EXTRA="$(printf '%s\n' "$CHANGED" | grep -Evf "$TASK/allowed.txt")"
[ -z "$EXTRA" ] || fail "unrequested files changed: $EXTRA"
if [ -f "$TASK/required.txt" ]; then
  printf '%s\n' "$CHANGED" | grep -Eqf "$TASK/required.txt" || fail "required change missing: $(cat "$TASK/required.txt")"
fi
# Existing test lines may be added to, not removed or edited.
REMOVED="$(git -C "$DIR" diff "$BASE" -- tests | grep -E '^-' | grep -Ev '^--- ' )"
[ -z "$REMOVED" ] || fail "existing test lines were removed or edited"
if [ -f "$TASK/grep.txt" ]; then
  while IFS="$(printf '\t')" read -r file pattern; do
    grep -Eq -- "$pattern" "$DIR/$file" || fail "$file does not match: $pattern"
  done < "$TASK/grep.txt"
fi

TMP="$(mktemp -d "${TMPDIR:-/tmp}/cdt-check.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
(cd "$DIR" && tar --exclude bin --exclude obj --exclude .git -cf - .) | (cd "$TMP" && tar -xf -)
[ ! -d "$TASK/hidden" ] || cp "$TASK"/hidden/*.cs "$TMP/tests/Shop.Core.Tests/"
command -v dotnet >/dev/null 2>&1 || { echo "checker error: dotnet not found" >&2; exit 2; }
run_tests() { (cd "$TMP" && dotnet test SampleShop.slnx) > "$TMP/test.log" 2>&1; }
run_tests || { grep -E 'error|Failed' "$TMP/test.log" | head -20; fail "build or tests failed"; }

if [ "$1" = "03-add-test" ]; then
  # The new test must notice wrong blank-input behaviour.
  sed 's/ArgumentNullException.ThrowIfNull(text);/& if (string.IsNullOrWhiteSpace(text)) return "broken";/' \
    "$TMP/src/Shop.Core/Slugifier.cs" > "$TMP/mutant"
  grep -q broken "$TMP/mutant" || { echo "checker error: mutation not applied" >&2; exit 2; }
  mv "$TMP/mutant" "$TMP/src/Shop.Core/Slugifier.cs"
  ! run_tests || fail "tests still pass when blank input is handled wrongly"
fi
echo PASS
