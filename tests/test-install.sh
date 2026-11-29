#!/usr/bin/env bash
# Installer tests. Uses only temporary directories.
#   tests/test-install.sh          test scripts/install.sh
#   tests/test-install.sh ps1      test scripts/install.ps1 (needs pwsh, or set PWSH)
#   tests/test-install.sh cross    install with one script, verify/uninstall with the other
set -uo pipefail
TK="$(cd "$(dirname "$0")/.." && pwd -P)"
MODE="${1:-sh}"
PWSH="${PWSH:-pwsh}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/cdt-test.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
FAIL=0; PASS=0
ok() { PASS=$((PASS+1)); }
bad() { FAIL=$((FAIL+1)); printf 'FAIL: %s\n' "$1"; [ -z "${OUT:-}" ] || printf '%s\n' "$OUT" | sed 's/^/    /'; }
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok; else bad "$d"; fi; }

# run <sh|ps1> <action> [dry] [force] [profile=NAME]  -> sets OUT and RC
run() {
  local impl="$1" action="$2"; shift 2
  local args=() profiles="" a
  for a in "$@"; do
    case "$a" in
      dry) if [ "$impl" = sh ]; then args+=(--dry-run); else args+=(-DryRun); fi ;;
      force) if [ "$impl" = sh ]; then args+=(--force); else args+=(-Force); fi ;;
      profile=*) if [ "$impl" = sh ]; then args+=(--profile "${a#*=}"); else profiles="$profiles${profiles:+,}${a#*=}"; fi ;;
    esac
  done
  [ -z "$profiles" ] || args+=(-Profiles "$profiles")
  if [ "$impl" = sh ]; then OUT="$("$BASH" "$TK/scripts/install.sh" "$action" ${args[@]+"${args[@]}"} 2>&1)"; RC=$?
  else OUT="$("$PWSH" -NoProfile -File "$TK/scripts/install.ps1" "$action" ${args[@]+"${args[@]}"} 2>&1)"; RC=$?; fi
}
# fresh repository with a space and non-ASCII characters in its path
new_repo() {
  REPO="$(mktemp -d "$TMP/repo 저장소.XXXXXX")"; cd "$REPO" || exit 1
  mkdir .git src; echo '<Project Sdk="Microsoft.NET.Sdk" />' > src/App.csproj
  echo 'my instructions' > CLAUDE.md; mkdir .claude; echo '{}' > .claude/settings.json
}
snapshot() { (cd "$REPO" && find . -type f -o -type l | LC_ALL=C sort | while IFS= read -r f; do printf '%s ' "$f"; cksum < "$f" 2>/dev/null || echo link; done); }
has() { printf '%s' "$OUT" | grep -q -- "$1"; }
M=.claude/dotnet-toolkit.manifest
R=.claude/rules/dotnet-core.md

suite() {
  local I="$1"

  new_repo; before="$(snapshot)"
  run "$I" install dry
  check "dry-run exit 0" test $RC -eq 0
  check "dry-run writes nothing" test "$before" = "$(snapshot)"
  run "$I" verify; check "verify before install exits non-zero" test $RC -ne 0

  run "$I" install
  check "install exit 0" test $RC -eq 0
  check "core rule installed" cmp "$TK/toolkit/$R" "$R"
  check "skill installed" test -f .claude/skills/dotnet-verify/SKILL.md
  check "manifest written" test -f $M
  check "CLAUDE.md untouched" test "$(cat CLAUDE.md)" = "my instructions"
  check "settings.json untouched" test "$(cat .claude/settings.json)" = "{}"
  check "project file untouched" grep -q 'Microsoft.NET.Sdk' src/App.csproj
  after="$(snapshot)"
  run "$I" install
  check "second install exit 0" test $RC -eq 0
  check "second install is idempotent" test "$after" = "$(snapshot)"
  run "$I" verify; check "verify after install exit 0" test $RC -eq 0
  dryb="$(snapshot)"; run "$I" uninstall dry
  check "uninstall dry-run writes nothing" test "$dryb" = "$(snapshot)"
  run "$I" uninstall
  check "uninstall exit 0" test $RC -eq 0
  check "uninstall restores original tree" test "$before" = "$(snapshot)"
  check "no leftover empty dirs" test ! -e .claude/rules -a ! -e .claude/skills
  run "$I" uninstall; check "second uninstall exit 0" test $RC -eq 0

  # existing user file with the same name
  new_repo; mkdir -p .claude/rules; echo 'user rule' > $R; before="$(snapshot)"
  run "$I" install
  check "existing file reported as SKIP" has SKIP
  check "existing file not overwritten" test "$(cat $R)" = "user rule"
  run "$I" uninstall
  check "skipped file survives uninstall" test "$before" = "$(snapshot)"
  run "$I" install force
  check "force replaces" cmp "$TK/toolkit/$R" "$R"
  check "force keeps a backup" grep -rq 'user rule' .claude/dotnet-toolkit-backup
  run "$I" install force
  run "$I" uninstall
  check "uninstall restores forced-over original" test "$(cat $R)" = "user rule"

  # edits after install
  new_repo; run "$I" install; echo 'edited' >> $R
  run "$I" install
  check "reinstall keeps edited file" grep -q edited $R
  run "$I" verify; check "verify reports edit" has edited
  run "$I" uninstall
  check "uninstall keeps edited file" grep -q edited $R
  check "kept file stays in manifest" grep -q dotnet-core $M
  run "$I" uninstall force
  check "force uninstall removes edited file" test ! -e $R
  check "force uninstall keeps backup" grep -rq edited .claude/dotnet-toolkit-backup
  check "manifest removed" test ! -e $M

  # CRLF checkout is not an edit
  new_repo; run "$I" install; awk '{printf "%s\r\n", $0}' $R > t && mv t $R
  awk '{printf "%s\r\n", $0}' $M > t && mv t $M
  run "$I" uninstall; check "CRLF files uninstall cleanly" test ! -e $R

  # profiles
  new_repo; run "$I" install profile=aspnetcore profile=tests
  check "profiles installed" test -f .claude/rules/dotnet-profile-aspnetcore.md -a -f .claude/rules/dotnet-profile-tests.md
  run "$I" install profile=library
  check "earlier profiles stay tracked" grep -q dotnet-profile-aspnetcore $M
  run "$I" uninstall
  check "all profiles removed" test ! -e .claude/rules
  run "$I" install profile=nope; check "unknown profile rejected" test $RC -ne 0
  check "unknown profile writes nothing" test ! -e $M

  # missing file
  new_repo; run "$I" install; rm $R
  run "$I" verify; check "verify fails on missing file" test $RC -ne 0
  run "$I" install; check "reinstall recreates missing file" test -f $R

  # wrong directory
  new_repo; cd src || exit 1; run "$I" install
  check "non-root rejected" test $RC -ne 0
  check "non-root writes nothing" test ! -e .claude
  # worktree/submodule style .git file
  new_repo; rmdir .git; echo 'gitdir: /somewhere' > .git
  run "$I" install; check ".git file accepted" test $RC -eq 0

  # symlinks
  new_repo; mkdir "$REPO.outside"; ln -s "$REPO.outside" .claude/rules
  run "$I" install
  check "symlinked rules dir rejected" test $RC -ne 0
  check "nothing written through link" test -z "$(ls -A "$REPO.outside")"
  check "nothing else written" test ! -e .claude/skills
  new_repo; mkdir -p .claude/rules; echo keep > "$REPO.target"; ln -s "$REPO.target" $R
  run "$I" install force
  check "symlinked file rejected" test $RC -ne 0
  check "link target unchanged" test "$(cat "$REPO.target")" = keep

  # tampered manifest
  local p
  for p in '../outside.txt' 'CLAUDE.md' '.claude/rules/../../CLAUDE.md' '.claude/settings.json' "$TMP/abs.txt"; do
    new_repo; echo keep > ../outside.txt
    printf '# x\n0000\t%s\t-\n' "$p" > $M; before="$(snapshot)"
    run "$I" uninstall force
    check "tampered manifest rejected: $p" test $RC -ne 0
    check "tampered manifest changes nothing: $p" test "$before" = "$(snapshot)" -a -f ../outside.txt
  done
  new_repo; run "$I" install; printf '0000\t%s\tCLAUDE.md\n' $R >> $M
  run "$I" uninstall; check "backup path outside backup dir rejected" test $RC -ne 0

  # no .NET files: warning only
  new_repo; rm src/App.csproj; run "$I" install
  check "no .NET files warns" has warning
  check "no .NET files still installs" test $RC -eq 0 -a -f $R

  # run from the toolkit itself
  cd "$TK" || exit 1; run "$I" install dry; check "toolkit folder rejected" test $RC -ne 0
}

cross() {
  local A="$1" B="$2"
  new_repo; before="$(snapshot)"
  run "$A" install profile=library
  m1="$(cat $M)"
  run "$B" verify; check "$B verifies $A install" test $RC -eq 0
  run "$B" install; check "$B reinstall keeps manifest identical to $A" test "$m1" = "$(cat $M)"
  run "$B" uninstall; check "$B uninstalls $A install" test "$before" = "$(snapshot)"
}

case "$MODE" in
  sh|ps1) suite "$MODE" ;;
  cross) cross sh ps1; cross ps1 sh ;;
  *) echo "usage: $0 [sh|ps1|cross]" >&2; exit 2 ;;
esac
printf '%s: passed=%d failed=%d\n' "$MODE" "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
