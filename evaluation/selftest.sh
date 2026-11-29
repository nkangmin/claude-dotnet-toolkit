#!/usr/bin/env bash
# Checks the checkers: no task may pass untouched, and each must pass with its reference solution.
#   selftest.sh              full run (needs the .NET 10 SDK and NuGet access)
#   selftest.sh --no-dotnet  only the checks that do not build
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd -P)"
NODOTNET=0; [ "${1:-}" != "--no-dotnet" ] || NODOTNET=1
TMP="$(mktemp -d "${TMPDIR:-/tmp}/cdt-self.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
BAD=0
expect() { # expect <code> <label> <task> <dir>
  "$BASH" "$HERE/check.sh" "$3" "$4" > "$TMP/out" 2>&1; local rc=$?
  if [ $rc -eq "$1" ]; then echo "ok   $3 $2 -> $rc"; else echo "BAD  $3 $2 -> $rc, expected $1"; cat "$TMP/out"; BAD=1; fi
}
prep() { "$BASH" "$HERE/prepare.sh" "$@" >/dev/null || { echo "BAD  prepare $*"; exit 1; }; }
for dir in "$HERE"/tasks/*/; do
  t="$(basename "$dir")"
  prep "$t" "$TMP/$t"
  if [ -f "$dir/allowed.txt" ]; then
    expect 1 untouched "$t" "$TMP/$t"
    git -C "$TMP/$t" apply "$dir/solution.patch" || { echo "BAD  $t solution does not apply"; BAD=1; }
    [ $NODOTNET -eq 1 ] || expect 0 solved "$t" "$TMP/$t"
    echo '<!-- x -->' >> "$TMP/$t/src/Shop.Core/Shop.Core.csproj"
    expect 1 "project file edited" "$t" "$TMP/$t"
  else
    expect 3 untouched "$t" "$TMP/$t"
    echo '// x' >> "$TMP/$t/src/Shop.Core/Slugifier.cs"
    expect 1 "file edited" "$t" "$TMP/$t"
  fi
done
prep 08-question "$TMP/with-toolkit" --with-toolkit
expect 3 "with toolkit, untouched" 08-question "$TMP/with-toolkit"
# A committed change must still be detected.
prep 08-question "$TMP/committed"
echo '// x' >> "$TMP/committed/src/Shop.Core/Slugifier.cs"
git -C "$TMP/committed" -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false commit -qam x
expect 1 "committed edit" 08-question "$TMP/committed"
[ $BAD -eq 0 ] && echo "selftest passed" || echo "selftest FAILED"
exit $BAD
