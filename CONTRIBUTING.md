# Contributing

- Keep guidance short and conditional. Say when a rule applies; do not impose an architecture, library or style.
- For a factual claim about Claude Code or .NET, add the source and date to `docs/research-notes.md`.
- No hooks, permission allow rules, network calls or dependencies without prior discussion in an issue.
- `install.sh` and `install.ps1` must behave the same. `install.sh` must work with Bash 3.2.
- Do not claim an improvement without results from `evaluation/`, including failures.

## Where things are
`toolkit/.claude/` installed files; `profiles/` optional rules (a new profile must also be added to both scripts);
`scripts/` installers; `tests/` installer tests; `evaluation/` tasks and checkers; `examples/` sample solution.

## Checks
CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)) runs these on pushes and pull requests, plus a Windows installer smoke test,
`shellcheck`, JSON checks, and `dotnet test` and `dotnet format --verify-no-changes` on the sample.
Before a pull request, run what applies and say in the pull request what you did not run.

```bash
bash tests/test-install.sh sh
```

```bash
bash tests/test-install.sh ps1
```

```bash
bash tests/test-install.sh cross
```

```bash
bash evaluation/selftest.sh
```

`ps1` and `cross` need PowerShell (`PWSH` can point to it). The self-test needs the .NET 10 SDK and NuGet access.
