#!/usr/bin/env bash
# Create a fresh task repository.  prepare.sh <task> <new-dir> [--with-toolkit]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd -P)"; TK="$(dirname "$HERE")"
[ $# -ge 2 ] || { echo "usage: $0 <task> <new-dir> [--with-toolkit]" >&2; exit 2; }
TASK="$HERE/tasks/$1"; OUT="$2"
[ -d "$TASK" ] || { echo "unknown task: $1" >&2; exit 2; }
[ ! -e "$OUT" ] && [ ! -e "$OUT.base" ] || { echo "already exists: $OUT or $OUT.base" >&2; exit 2; }
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd -P)"
(cd "$TK/examples/SampleShop" && tar --exclude bin --exclude obj -cf - .) | (cd "$OUT" && tar -xf -)
cd "$OUT"
git init -q
[ ! -f "$TASK/setup.patch" ] || git apply "$TASK/setup.patch"
[ "${3:-}" != "--with-toolkit" ] || "$BASH" "$TK/scripts/install.sh" install --profile aspnetcore >/dev/null
git add -A
git -c user.name=eval -c user.email=eval@example.invalid -c commit.gpgsign=false commit -qm start
git rev-parse HEAD > "$OUT.base"   # kept outside the repository
echo "Prepared: $OUT"
echo "Request:  $(cat "$TASK/request.txt")"
