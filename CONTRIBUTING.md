# Contributing

- Keep guidance short and conditional. Say when a rule applies; do not impose an architecture, library or style.
- For a factual claim about Claude Code or .NET, add the source and date to `docs/research-notes.md`.
- No hooks, permission allow rules, network calls or dependencies without prior discussion in an issue.
- `install.sh` and `install.ps1` must behave the same. `install.sh` must work with Bash 3.2.
- Do not claim an improvement without results from `evaluation/`, including failures.

## The `dotnet-csharp` plugin
Files are in `plugins/dotnet-csharp/`. For a change there:

```bash
claude plugin validate plugins/dotnet-csharp --strict
```

Then run the eval cases the change can affect (add `--case <name>`; the full command and last results are in
[docs/plugin-release.md](docs/plugin-release.md)), and the whole suite before a release. Evals use your model quota.
If you cannot run them, say so. A new capability needs a case that should use it; a change to the skill description
also needs the negative case `unrelated-python`.

A change to the skill description, agent or model definitions, permissions, dependencies, hooks or install steps is
release-impacting: raise `version`, add a `CHANGELOG.md` entry, and describe any migration. Do not rename the plugin
without a `renames` entry in `marketplace.json`.

Review looks at correctness, security, compatibility, evidence, scope, added context cost, and whether a new agent or
reference is justified.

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
