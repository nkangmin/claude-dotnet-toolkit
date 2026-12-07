---
name: engineering
description: Load this first whenever the code involved is C# or .NET (.cs, .csproj, .sln, .slnx files, MSBuild, NuGet, dotnet CLI, ASP.NET Core), even if the user does not name the language and even for a one-line bug fix. Covers fixing, implementing, debugging, reviewing, explaining, build or test failures, performance, and model inference. It holds the checks for target framework and language version that a small edit can break. Not for code in other languages.
---

# .NET and C# engineering

The user's request and the repository's own guidance override this skill. Facts about a particular repository come from its files and tools, not from this skill or from memory.

## Understand before editing

- Identify the requested outcome, the affected code, its callers, and the compatibility boundaries (public API, serialized data, configuration, database schema, network contracts).
- Read what applies: `CLAUDE.md`, `AGENTS.md`, README, CONTRIBUTING, CI workflows, and `git status`. Preserve uncommitted work and unrelated files.
- Determine what the task depends on:

| Question | Where to look |
|---|---|
| SDK and test runner | `global.json`, `dotnet --version`, `dotnet --list-sdks` |
| Target frameworks and platforms | `.csproj`, `Directory.Build.props` / `.targets` |
| C# version, nullable, warnings | `LangVersion` (if unset, the target framework decides), `Nullable`, `TreatWarningsAsErrors` |
| Analyzers and style | `.editorconfig`, `.globalconfig`, `AnalysisLevel`, analyzer packages |
| Packages, versions and feeds | `.csproj`, `Directory.Packages.props`, `NuGet.config`, `packages.lock.json` |
| Hosting model and architecture | entry point, host builder, project references |
| Deployment environment and limits | Dockerfiles, deployment manifests, CI, configuration files |
| Real build and test commands | CI files and build scripts |

- Ask a question only when missing information blocks an important decision. Otherwise state the assumption and continue.

## Choose the implementation

- Use only language features and APIs that the actual compiler and every target framework support. Confirm an uncertain API in the referenced package version or official documentation.
- Prefer clear, correct code that matches the repository. Adopt a newer feature (records, pattern matching, generics, source generators, `Span<T>`, pooling, SIMD, AOT) only for a concrete benefit that fits its compatibility, lifetime, and maintenance constraints.
- Where relevant, check:
  - **Nullability:** fix the contract or the flow; `!` only hides the warning.
  - **Errors:** keep exception types and stack traces callers rely on; do not swallow failures.
  - **Cancellation and async:** pass `CancellationToken` through to the work; avoid blocking on tasks.
  - **Ownership:** know who disposes each `IDisposable` / `IAsyncDisposable`.
  - **Concurrency:** identify shared mutable state and what is not thread-safe.
  - **Public contracts:** adding a parameter or interface member, renaming, or changing defaults can break callers.
  - **Security and privacy:** validate untrusted input; keep secrets and personal data out of source, logs and error responses.
  - **Observability:** keep the logs, metrics and traces operators rely on.
- Avoid new dependencies, abstractions, rewrites, and warning suppressions the task does not need. Ask before adding or upgrading a package, or changing the SDK, target frameworks, or `LangVersion`.
- Do not hand-edit generated code.
- Explain any behavior change that goes beyond the request.

## Framework checks

Confirm from project files that the framework and version are in use, then apply the matching checks. For other frameworks, follow the repository's patterns and that version's official documentation.

- **ASP.NET Core** (`Microsoft.NET.Sdk.Web` or an ASP.NET Core framework reference): middleware order; DI lifetimes (no scoped service captured by a singleton); authentication and authorization on new endpoints; request validation; request cancellation; consistent error responses.
- **Libraries and multi-targeted projects:** source, binary, and behavioral compatibility; every `TargetFramework`; trimming or AOT warnings when the project declares those requirements.

## When to read a reference

Read only the one the task calls for.

- Before delegating to subagents or choosing a model or effort for one: read [references/delegation.md](references/delegation.md). Small or tightly coupled changes need no delegation.
- Performance, memory, throughput, or latency work: read [references/performance.md](references/performance.md) first.
- Machine learning, Hugging Face, ONNX, or any model inference, only when the repository already uses it or the user asks for it: read [references/model-inference.md](references/model-inference.md) first.

## Debug

Reproduce, then find the cause before changing code. Start from the first real error, not the last line. Do not skip or weaken tests, suppress diagnostics, or retarget to make a failure disappear.

## Review

Report findings with `file:line` and a concrete failure case, most severe first. Separate confirmed defects from suspicions, and defects from style preferences.

## Verify and report

- `dotnet restore`, `build`, `test`, and `format` can execute repository and package code. Ask first if the repository may be untrusted.
- Use the commands from CI or scripts; fall back to `dotnet build` and `dotnet test` on the affected project. Widen when shared code changed.
- Add or update tests when needed to protect changed behavior.
- A test filter that matches nothing is not a pass: read the executed and skipped counts. A pass on one target framework says nothing about the others.
- Run `dotnet format` with `--verify-no-changes` unless rewriting files is intended.
- Review the final diff for unrelated edits, generated files, secrets, and compatibility breaks.
- Report what changed, which commands ran and their results, and what was not run and why. If the SDK or a workload is missing, say the change is unverified.
