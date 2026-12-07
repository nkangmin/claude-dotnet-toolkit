---
name: dotnet-modernize
description: Modernize an existing C#/.NET repository in verified stages - build settings, code style, folder layout and namespaces, language features, measured performance.
disable-model-invocation: true
---

# Modernize a .NET repository

Goal: current idioms and measured speed with the build and tests green after every stage. Using a feature is not a goal; use it where it makes code clearer or measurably faster.

Calling this skill allows the style, layout and language changes below. It does **not** allow changing the SDK, target frameworks, `LangVersion`, package versions, public API or architecture: ask for each.

## Stage 0: baseline (always)
1. Run the `dotnet-survey` skill. In a repository the user may not trust, ask before running anything.
2. Require a clean `git status`; create a branch `modernize/<date>`. No git or uncommitted work: stop and ask.
3. `dotnet build` and `dotnet test`. Record warnings, failures and test counts. If the build fails, stop and report.
4. Tell the user which projects have no tests (behaviour there cannot be verified), then show the stages and ask which to run.

## Stages
Read a stage's file only when you start that stage.

| Stage | File |
|---|---|
| 1 Build settings and analyzers | [setup.md](setup.md) |
| 2 Code style and language features | [style.md](style.md) |
| 3 Folder layout and namespaces | [structure.md](structure.md) |
| 4 Performance | [performance.md](performance.md) |

## Gate after every stage
- `dotnet build`: no errors, no new warnings. `dotnet test`: same or more tests executed, no new failures.
- Pass: commit the stage on the branch. Fail twice: discard only that stage's changes and report why.
- Never suppress a warning or weaken a test to pass the gate. Never push.

## Keep token use low
- Let `dotnet format` edit; do not rewrite by hand what it can fix.
- Do not read whole files to find violations; use the tool's diagnostic list.
- Trim command output to errors, warnings and the summary.

Final report: per stage, what changed, commands with results, test counts, what was skipped and why.
