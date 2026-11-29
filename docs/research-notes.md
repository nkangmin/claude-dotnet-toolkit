# Research notes

All sources checked 2026-11-29, retrieved by AI research agents. They were not independently re-read by a person,
and some pages were read only in part. Re-check before relying on a detail.

"Source says" and "Toolkit choice" are kept apart. No source shows that this toolkit improves results.

## Claude Code
Base: <https://code.claude.com/docs/en/> (memory, skills, hooks, sub-agents, settings, permissions, permission-modes).

| Source says | Toolkit choice | Uncertainty |
|---|---|---|
| Rules live in `.claude/rules/`; `paths` frontmatter scopes them; unparseable frontmatter loads unconditionally (memory) | Core rule unscoped, two scoped | Changes between versions |
| AGENTS.md is read natively only without a CLAUDE.md at or above the directory (2.1.277+) (memory) | Never create CLAUDE.md | Not reproduced here |
| Skill descriptions stay in context, bodies load on use; `allowed-tools` pre-approves (skills) | Short descriptions, no `allowed-tools` | Page partly read |
| Repository hooks can run without a trust prompt in `-p` mode (hooks) | No hooks | Page partly read |
| Evaluation order is deny, ask, allow; Bash patterns are not a security boundary (permissions) | `ask` example only, with caveat | Shell file writes unverified |

## Microsoft and test framework documentation
`L` = <https://learn.microsoft.com/en-us>

| Source | Source says | Toolkit choice | Uncertainty |
|---|---|---|---|
| [Support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core) | 10 and 11 supported; 8 and 9 ended 2026-11-10 | Compatibility table | Dates change |
| L/lifecycle/products/microsoft-net-framework | Framework has its own lifecycle | No support claim | |
| L/dotnet/core/tools/dotnet-build, dotnet-format, dotnet-test, dotnet-test-mtp | Implicit restore; `--verify-no-changes`; VSTest and Microsoft.Testing.Platform differ | Verify skill checks the runner | NUnit filtering on MTP unverified |
| L/dotnet/core/testing/microsoft-testing-platform-troubleshooting | MTP has an exit code for zero tests | Zero tests is not a pass | |
| L/dotnet/fundamentals/code-analysis/overview | Analyzer defaults depend on target and project style | Survey reads analyzer settings | |
| L/visualstudio/msbuild/customize-by-directory | First `Directory.Build.props` found upward wins unless it imports the parent | Project-files rule | |
| L/nuget/consume-packages/central-package-management | Versions live in `Directory.Packages.props` | Project-files rule | |
| L/dotnet/core/tools/global-json | SDK selection and roll-forward | Never change it silently | |
| L/dotnet/csharp/asynchronous-programming/async-scenarios; L/dotnet/standard/asynchronous-programming-patterns/common-async-bugs and task-based-asynchronous-pattern-tap; L/dotnet/api/system.threading.tasks.valuetask-1 | Guidance on blocking, `Task.Run`, `async void`, cancellation, `ValueTask` | Async rule as contextual questions | Wording condensed by this project |

No official statement was found that fully defines CLI limits for legacy projects.

## Research
### SWE-Sharp-Bench
Mhatre, Bajpai, Gulwani, Murphy-Hill, Soares. <https://arxiv.org/abs/2511.02352> (v3, 2025-11-18; no venue found). Read through text extraction.
- Reports 150 instances from C# repositories and lower success for the tested agents on C# than comparable Python results.
- Limits: sample size, no difficulty labels, possible contamination, single attempts, prompts adapted from Python. Some counts in the extracted text conflict.
- Toolkit choice (our proposal): inspect project relationships, avoid arbitrary SDK/package changes, verify at repository level.
- It does **not** test this toolkit or these models in your repository.

### Async C# study
Okur, Hartveld, Dig, van Deursen. "A Study and Toolkit for Asynchronous Programming in C#", ICSE 2014, doi:10.1145/2568225.2568309. Partly read.
- Studied 1,378 Windows Phone apps and found frequent async misuse, such as `async void` outside event handlers and blocking calls.
- Limits: old, platform-specific corpus. It is not current API guidance; do not generalise its rates.
- Toolkit choice: only motivates having an async checklist. The checklist content comes from the Microsoft pages above.
