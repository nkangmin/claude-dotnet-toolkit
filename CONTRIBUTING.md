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
There is no CI in this repository yet, so these are run by hand.
Run what applies and say in the pull request what you did not run.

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
