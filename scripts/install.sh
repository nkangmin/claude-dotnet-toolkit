#!/usr/bin/env bash
# Claude Dotnet Toolkit installer. Run from the root of YOUR repository.
# Writes only under .claude/. No network, no sudo, runs no project code.
set -euo pipefail

VERSION="0.1.0"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
MANIFEST=".claude/dotnet-toolkit.manifest"
BACKUP_ROOT=".claude/dotnet-toolkit-backup"
TAB="$(printf '\t')"

usage() {
  cat <<'EOF'
Usage: install.sh [install|uninstall|verify] [options]
  --dry-run          show what would change, write nothing
  --force            overwrite/remove files that differ (a backup is kept)
  --profile NAME     also install a profile (repeatable): aspnetcore, library,
                     console-worker, tests, legacy, multitarget
Run from the repository root (the directory that contains .git).
EOF
}

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

ACTION="install"; DRY=0; FORCE=0; PROFILES=""
while [ $# -gt 0 ]; do
  case "$1" in
    install|uninstall|verify) ACTION="$1" ;;
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --profile)
      [ $# -ge 2 ] || die "--profile needs a name"
      case "$2" in
        aspnetcore|library|console-worker|tests|legacy|multitarget) PROFILES="$PROFILES $2" ;;
        *) die "unknown profile: $2" ;;
      esac
      shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
  shift
done

ROOT="$(pwd -P)"
[ -e "$ROOT/.git" ] || die "$ROOT is not a repository root (no .git). cd to the root first."
[ "$ROOT" != "$SRC" ] || die "run this from your own repository, not from the toolkit folder."

if command -v shasum >/dev/null 2>&1; then SHA="shasum -a 256"
elif command -v sha256sum >/dev/null 2>&1; then SHA="sha256sum"
else die "need shasum or sha256sum"; fi

# Hash ignores CR so a CRLF checkout does not look like a user edit.
hash_of() { tr -d '\r' < "$1" | $SHA | awk '{print $1}'; }

# Only these locations may ever be written or removed, whatever the manifest says.
check_rel() {
  case "$1" in
    /*|*\\*|*..*|*//*) die "unsafe path in manifest or payload: $1" ;;
    .claude/rules/*|.claude/skills/*|"$BACKUP_ROOT"/*) ;;
    *) die "path outside toolkit locations: $1" ;;
  esac
}

# Refuse to read or write through a symlink anywhere below the repository root.
no_symlink() {
  local rest="$1" cur="$ROOT" part
  while [ -n "$rest" ]; do
    part="${rest%%/*}"
    if [ "$part" = "$rest" ]; then rest=""; else rest="${rest#*/}"; fi
    cur="$cur/$part"
    [ ! -L "$cur" ] || die "$cur is a symlink; refusing to follow it"
  done
}

no_symlink "$MANIFEST"
no_symlink "$BACKUP_ROOT"

# Manifest lines: sha256 <TAB> path <TAB> backup-of-original-or-dash
ENTRIES=""
if [ -f "$MANIFEST" ]; then
  while IFS="$TAB" read -r h p b || [ -n "$h" ]; do
    h="${h%$'\r'}"; b="${b%$'\r'}"
    case "$h" in ''|'#'*) continue ;; esac
    check_rel "$p"
    [ "$b" = "-" ] || { check_rel "$b"; case "$b" in "$BACKUP_ROOT"/*) ;; *) die "bad backup path: $b" ;; esac; }
    ENTRIES="$ENTRIES$h$TAB$p$TAB$b
"
  done < "$MANIFEST"
fi

entry_for() { printf '%s' "$ENTRIES" | awk -F "$TAB" -v p="$1" '$2==p {print; exit}'; }
drop_entry() { ENTRIES="$(printf '%s' "$ENTRIES" | awk -F "$TAB" -v p="$1" '$2!=p')"; [ -z "$ENTRIES" ] || ENTRIES="$ENTRIES
"; }
set_entry() { drop_entry "$2"; ENTRIES="$ENTRIES$1$TAB$2$TAB$3
"; }

save_manifest() {
  [ "$DRY" -eq 0 ] || return 0
  if [ -z "$ENTRIES" ]; then rm -f "$MANIFEST"; return 0; fi
  mkdir -p .claude
  { printf '# claude-dotnet-toolkit %s\n' "$VERSION"; printf '%s' "$ENTRIES" | LC_ALL=C sort -t "$TAB" -k2; } > "$MANIFEST.tmp"
  mv "$MANIFEST.tmp" "$MANIFEST"
}

STAMP="$(date -u +%Y%m%dT%H%M%SZ)-$$"
BACKUP_PATH=""
backup() {
  BACKUP_PATH="$BACKUP_ROOT/$STAMP/$1"
  no_symlink "$BACKUP_PATH"
  [ "$DRY" -eq 0 ] || return 0
  mkdir -p "$(dirname "$BACKUP_PATH")"
  cp -p "$1" "$BACKUP_PATH"
}

put() { [ "$DRY" -eq 0 ] || return 0; mkdir -p "$(dirname "$2")"; cp "$1" "$2"; }

inspect() {
  say "Repository: $ROOT"
  local found
  found="$(find . -maxdepth 4 \( -name .git -o -name node_modules -o -name bin -o -name obj \) -prune -o -type f \
    \( -name '*.sln' -o -name '*.slnx' -o -name '*.csproj' -o -name global.json -o -name 'Directory.*.props' \
       -o -iname NuGet.config -o -name .editorconfig \) -print 2>/dev/null | LC_ALL=C sort | head -40)"
  if [ -n "$found" ]; then say "Found .NET files (not modified):"; printf '%s\n' "$found" | sed 's/^/  /'
  else say "warning: no .NET solution or project files found within 4 levels."; fi
  local f
  for f in CLAUDE.md .claude/CLAUDE.md AGENTS.md .claude/settings.json; do
    [ -e "$f" ] && say "Existing $f (will not be touched)"
  done
  return 0
}

# Prints "source<TAB>destination" for the base payload plus selected profiles.
payload() {
  local f name
  (cd "$SRC/toolkit" && find .claude -type f -name '*.md' | LC_ALL=C sort) | while IFS= read -r f; do
    printf '%s\t%s\n' "$SRC/toolkit/$f" "$f"
  done
  for name in $(
    { printf '%s\n' $PROFILES
      printf '%s' "$ENTRIES" | sed -n "s|.*$TAB\.claude/rules/dotnet-profile-\([a-z-]*\)\.md$TAB.*|\1|p"
    } | LC_ALL=C sort -u); do
    [ -f "$SRC/profiles/$name.md" ] || continue
    printf '%s\t%s\n' "$SRC/profiles/$name.md" ".claude/rules/dotnet-profile-$name.md"
  done
}

do_install() {
  [ -d "$SRC/toolkit/.claude" ] || die "payload not found next to this script: $SRC/toolkit"
  inspect
  [ "$DRY" -eq 0 ] || say "DRY RUN: nothing will be written."
  local list src dst new cur entry old_hash old_backup
  local created=0 updated=0 same=0 skipped=0
  list="$(payload)"
  # Validate every destination before writing anything.
  while IFS="$TAB" read -r src dst; do check_rel "$dst"; no_symlink "$dst"; done <<EOF
$list
EOF
  while IFS="$TAB" read -r src dst; do
    new="$(hash_of "$src")"
    entry="$(entry_for "$dst")"
    old_hash=""; old_backup="-"
    if [ -n "$entry" ]; then
      old_hash="$(printf '%s' "$entry" | cut -f1)"; old_backup="$(printf '%s' "$entry" | cut -f3)"
    fi
    if [ ! -e "$dst" ]; then
      say "  create    $dst"; put "$src" "$dst"; set_entry "$new" "$dst" "$old_backup"; created=$((created+1))
    elif [ ! -f "$dst" ]; then
      say "  CONFLICT  $dst is not a regular file; skipped"; skipped=$((skipped+1))
    else
      cur="$(hash_of "$dst")"
      if [ "$cur" = "$new" ]; then
        say "  unchanged $dst"; same=$((same+1))
        [ -z "$entry" ] || set_entry "$new" "$dst" "$old_backup"
      elif [ -n "$entry" ] && [ "$cur" = "$old_hash" ]; then
        backup "$dst"; say "  update    $dst (previous: $BACKUP_PATH)"
        put "$src" "$dst"; set_entry "$new" "$dst" "$old_backup"; updated=$((updated+1))
      elif [ "$FORCE" -eq 1 ]; then
        backup "$dst"; say "  overwrite $dst (backup: $BACKUP_PATH)"
        # Remember the first user-owned original so uninstall can restore it.
        [ -n "$entry" ] || old_backup="$BACKUP_PATH"
        put "$src" "$dst"; set_entry "$new" "$dst" "$old_backup"; updated=$((updated+1))
      else
        say "  SKIP      $dst differs from the toolkit version (use --force to replace, with backup)"
        skipped=$((skipped+1))
      fi
    fi
    save_manifest
  done <<EOF
$list
EOF
  say "Summary: created=$created updated=$updated unchanged=$same skipped=$skipped"
  if [ "$DRY" -eq 0 ]; then
    say "Review with: git status --short .claude"
    say "Add to .gitignore if you commit .claude/: $BACKUP_ROOT/"
  fi
}

do_uninstall() {
  [ -n "$ENTRIES" ] || { say "No manifest ($MANIFEST); nothing to uninstall."; return 0; }
  [ "$DRY" -eq 0 ] || say "DRY RUN: nothing will be written."
  local list h p b removed=0 kept=0
  list="$(printf '%s' "$ENTRIES")"
  while IFS="$TAB" read -r h p b; do
    no_symlink "$p"; [ "$b" = "-" ] || no_symlink "$b"
  done <<EOF
$list
EOF
  while IFS="$TAB" read -r h p b; do
    if [ ! -e "$p" ]; then
      say "  gone      $p"
    elif [ "$(hash_of "$p")" != "$h" ] && [ "$FORCE" -eq 0 ]; then
      say "  KEEP      $p was edited after install (use --force to remove, with backup)"
      kept=$((kept+1)); continue
    else
      [ "$(hash_of "$p")" = "$h" ] || { backup "$p"; say "  backup    $BACKUP_PATH"; }
      if [ "$b" != "-" ] && [ -f "$b" ]; then say "  restore   $p"; put "$b" "$p"
      else say "  remove    $p"; [ "$DRY" -ne 0 ] || rm -f "$p"; fi
      removed=$((removed+1))
    fi
    drop_entry "$p"; save_manifest
  done <<EOF
$list
EOF
  if [ "$DRY" -eq 0 ]; then
    # rmdir only succeeds on empty directories.
    rmdir .claude/skills/dotnet-* .claude/skills .claude/rules .claude 2>/dev/null || true
  fi
  say "Summary: removed=$removed kept=$kept"
  [ ! -d "$BACKUP_ROOT" ] || say "Backups remain in $BACKUP_ROOT/ (delete when no longer needed)."
}

do_verify() {
  inspect
  local h p b bad=0 n=0
  if [ -z "$ENTRIES" ]; then say "Toolkit: no manifest (not installed by script, or copied manually)."; bad=1
  else
    while IFS="$TAB" read -r h p b; do
      [ -n "$h" ] || continue
      n=$((n+1)); no_symlink "$p"
      if [ ! -f "$p" ]; then say "  MISSING   $p"; bad=1
      elif [ "$(hash_of "$p")" != "$h" ]; then say "  edited    $p"
      else say "  ok        $p"; fi
    done <<EOF
$ENTRIES
EOF
    say "Toolkit files tracked: $n"
  fi
  if command -v dotnet >/dev/null 2>&1; then say "Installed .NET SDKs:"; dotnet --list-sdks | sed 's/^/  /'
  else say "dotnet not found on PATH: install the SDK your repository requires: https://dotnet.microsoft.com/download"; fi
  [ -f global.json ] && { say "global.json (root):"; sed 's/^/  /' global.json; }
  say "No build, restore or test was run."
  return $bad
}

case "$ACTION" in
  install) do_install ;;
  uninstall) do_uninstall ;;
  verify) do_verify ;;
esac
