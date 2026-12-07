#!/usr/bin/env bash
# Runs `claude plugin eval` on a temporary copy of the plugin with the cases added.
# The cases live outside the plugin because the plugin directory rejects scripts in a submission.
# Usage: bash evaluation/plugin-eval.sh [claude plugin eval options]
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
cp -R "$root/plugins/dotnet-csharp" "$tmp/dotnet-csharp"
cp -R "$root/evaluation/plugin-evals" "$tmp/dotnet-csharp/evals"
rm -rf "$tmp/dotnet-csharp/evals/results"
claude plugin eval "$tmp/dotnet-csharp" --scaffold --trust-plugin --no-publish \
  --output-dir "$root/evaluation/plugin-evals/results/$(date +%Y%m%d-%H%M%S)" "$@"
