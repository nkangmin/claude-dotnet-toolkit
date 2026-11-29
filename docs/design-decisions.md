# Design decisions

Choices made by this project. They are proposals, not findings from the cited papers.

| Decision | Reason | Cost |
|---|---|---|
| Core guidance in `.claude/rules/dotnet-core.md`, not `CLAUDE.md` | The installer never has to create or merge a user's file. A new CLAUDE.md can also stop AGENTS.md loading. This departs from the usual "small CLAUDE.md" layout. | Users add project facts to CLAUDE.md themselves |
| Path-scoped rules for async and project files | Load only when relevant | A rule may not be loaded before the first matching file is read |
| Two skills (survey, verify) without `allowed-tools` | Repeated procedures, loaded on demand; `allowed-tools` pre-approves tools rather than restricting them | Normal permission prompts apply |
| No hooks | Nothing here is both deterministic and safe across repositories; an automatic build or format hook would run repository code | No enforcement |
| No subagents | No task here justifies the extra context and cost | |
| `settings.json` is never edited; optional `ask` example | Merging JSON risks user settings; no `allow` rules are shipped | Manual step |
| Payload under `toolkit/.claude/` | Working on the toolkit does not load it | One extra directory level |
| Manifest with content hashes | Predictable update and uninstall; user edits are detected | One extra file in `.claude/` |
| Installer only runs at the current repository root | No target argument that could point elsewhere | `cd` first |
| Profiles installed as rules | Visible and removable | They load every session |
| No framework assumptions (EF Core, MediatR, CQRS, Clean Architecture...) | Existing repository patterns take priority | Less specific advice |
| MIT license | Short, permissive | |
