---
name: dotnet-survey
description: Inspect a C#/.NET repository (solutions, SDK, target frameworks, project references, test runner, build commands) before a non-trivial change or when asked how the repository is set up. Read-only.
---

# Survey a .NET repository

Read only. Do not restore or build during the survey. Look only as far as the task needs; skip steps whose answer you already have.

1. Root and branch: `git rev-parse --show-toplevel`, `git status --short --branch`. Note uncommitted work so you do not overwrite it.
2. Instructions: CLAUDE.md, AGENTS.md, README, CONTRIBUTING, CI files (`.github/workflows/`, `azure-pipelines.yml`, `build.*`). CI usually holds the real build and test commands.
3. Solutions and projects: `*.sln`, `*.slnx`, `*.slnf`, `*.csproj`.
4. SDK: `global.json` (version, `rollForward`, `test.runner`), then `dotnet --version` and `dotnet --list-sdks`.
5. Targets: `TargetFramework` / `TargetFrameworks` in project files and in `Directory.Build.props`. Note multi-targeting and platform-specific targets (`-windows`, `-android`, ...).
6. Shared settings: `Directory.Build.props`/`.targets`, `Directory.Packages.props`, `NuGet.config`, `.editorconfig`, `.globalconfig`.
7. References: `ProjectReference` entries for the projects you will touch, and who depends on them.
8. Language and analysis: `Nullable`, `LangVersion`, `TreatWarningsAsErrors`, `AnalysisLevel`, `AnalysisMode`, `EnforceCodeStyleInBuild`.
9. Tests: test projects, framework (xUnit, NUnit, MSTest, TUnit) and runner (VSTest or Microsoft.Testing.Platform). Command and filter syntax depend on both.
10. Legacy: a project without an `Sdk` attribute, or targeting .NET Framework, may need MSBuild / Visual Studio on Windows. Check before promising a build.

Report briefly: what you found with file paths, the commands you intend to use, and anything you could not determine. Do not guess.
