---
name: dotnet-verify
description: Verify C#/.NET changes with the repository's own build, test, format and analyzer commands and report what passed, failed or was not run. Use after changing code or when asked to check a change or diagnose a build or test failure.
---

# Verify a .NET change

Prefer the repository's documented commands (scripts, CI file, README) over the defaults below. In a repository the user may not trust, ask first: these steps execute repository and package code.

## Order
1. **Baseline.** Where practical, know what already failed before your change, so you can separate old failures from new ones. Do not stash or discard the user's work to get a baseline without asking.
2. **Build** the affected project or solution: `dotnet build <path>`. Restore happens implicitly; if it fails for network or feed reasons, report that, do not edit feeds.
3. **Test** the closest test project first, then widen if the change is shared. Check the runner before writing the command:
   - VSTest (default): `dotnet test <project> --filter "FullyQualifiedName~Name"`
   - Microsoft.Testing.Platform (`global.json` has `test.runner`): `dotnet test --project <project>`; filter options depend on the test framework.
   - A filter that matches zero tests is **not** a pass. Report the executed and skipped counts.
4. **Format**, only if the repository uses it: `dotnet format <path> --verify-no-changes --include <changed files>`. Running without `--verify-no-changes` rewrites files; check the scope and ask first.
5. **Analyzers**: read new warnings from the build for the code you changed.

## Multi-targeting
Passing on one target framework does not verify the others. Build all targets; say which ones you tested.

## Failures
- Read the first real error, not the last line. Fix the cause; do not suppress warnings, skip or weaken tests, or retarget to make it pass.
- If the test itself looks wrong, explain why and ask before changing it.

## Report
- Commands run, each with pass / fail and test counts
- Failures that existed before your change
- Not run, and why (missing SDK or workload, OS requirement, external service, time)
