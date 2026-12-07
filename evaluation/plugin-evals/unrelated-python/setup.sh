#!/usr/bin/env bash
set -euo pipefail
cat > "stats.py" <<'FIXTURE'
def average(values):
    return sum(values) / len(values)
FIXTURE
